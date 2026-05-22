/**
 * Vivado VHDL Testbench Runner Extension - PRODUCTION VERSION
 *
 * Features:
 * - Proper project cleanup before compilation
 * - Captures compilation errors from xvhdl.log
 * - Reads xsim simulate.log for test results
 * - Clear error reporting to LLM
 * - Handles timeouts gracefully
 * - Properly handles Windows line endings
 */

import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";
import { Type } from "typebox";
import { execSync } from "node:child_process";
import { existsSync, readdirSync, readFileSync, mkdirSync, rmSync, writeFileSync } from "node:fs";
import { resolve, join } from "node:path";

const VIVADO_BIN = process.env.VIVADO_BIN || "D:\\Windows\\Programy\\FPGA\\2025.2\\Vivado\\bin";
const TESTBENCH_DIR = process.env.TESTBENCH_DIR || "./tb";
const VHDL_SOURCE_DIR = process.env.VHDL_SOURCE_DIR || "./src";
const WORK_DIR = ".vivado_sim_work";

interface TestbenchInfo {
	name: string;
	path: string;
	size: number;
	hasAssertions: boolean;
}

interface SimulationResult {
	success: boolean;
	testbench: string;
	duration: number;
	output: string;
	errors: string[];
	assertions: string[];
	warnings: string[];
	logsDir: string;
	compilationErrors?: string[];
}

function findTestbenches(cwd: string): TestbenchInfo[] {
	const tbPath = resolve(cwd, TESTBENCH_DIR);
	if (!existsSync(tbPath)) return [];

	const files = readdirSync(tbPath);
	const testbenches: TestbenchInfo[] = [];

	files.forEach((file) => {
		if ((file.endsWith("_tb.vhd") || file.endsWith("_test.vhd") || file.endsWith("_testbench.vhd")) && file.endsWith(".vhd")) {
			const filePath = join(tbPath, file);
			const stat = require("node:fs").statSync(filePath);
			const content = readFileSync(filePath, "utf-8");
			const hasAssertions = content.includes("assert ") || content.includes("report ") || content.includes("ASSERT ") || content.includes("REPORT ");

			testbenches.push({ name: file, path: filePath, size: stat.size, hasAssertions });
		}
	});

	return testbenches.sort((a, b) => a.name.localeCompare(b.name));
}

function extractEntityName(filePath: string): string | null {
	try {
		const content = readFileSync(filePath, "utf-8");
		const match = content.match(/entity\s+(\w+)\s+is/i);
		return match ? match[1] : null;
	} catch {
		return null;
	}
}

function findSourceFiles(cwd: string): string[] {
	const srcPath = resolve(cwd, VHDL_SOURCE_DIR);
	if (!existsSync(srcPath)) return [];
	const files = readdirSync(srcPath);
	return files.filter((f) => f.endsWith(".vhd")).map((f) => join(srcPath, f));
}

function tclPath(filePath: string): string {
	return filePath.replace(/\\/g, "/");
}

function createSimulationTcl(testbenchPath: string, sourceFiles: string[], outputDir: string, cwd: string): string {
	const entityName = extractEntityName(testbenchPath) || "tb";
	const projName = `sim_proj_${entityName}`;
	const projDir = tclPath(resolve(outputDir, `vivado_proj_${entityName}`));

	const tclLines = [
		"# Vivado TCL Simulation Script",
		"",
		`file mkdir "${projDir}"`,
		`create_project -force ${projName} "${projDir}"`,
		`set_property simulator_language mixed [current_project]`,
		...sourceFiles.map((f) => `add_files "${tclPath(f)}"`),
		`add_files "${tclPath(testbenchPath)}"`,
		`set_property top ${entityName} [current_fileset -simset]`,
		`launch_simulation -simset sim_1 -mode behavioral`,
		"run 100us",
		"close_sim",
		"exit",
	];

	return tclLines.join("\n");
}

/**
 * Read and parse xvhdl.log for compilation errors
 */
function readCompilationErrors(workDir: string, entityName: string): string[] {
	const xvhdlLogPath = resolve(workDir, `vivado_proj_${entityName}/sim_proj_${entityName}.sim/sim_1/behav/xsim/xvhdl.log`);
	const errors: string[] = [];

	if (!existsSync(xvhdlLogPath)) return errors;

	try {
		const content = readFileSync(xvhdlLogPath, "utf-8");
		const lines = content.split("\n");

		lines.forEach((line) => {
			if (line.match(/ERROR:/i)) {
				const match = line.match(/ERROR:\s*\[([^\]]+)\]\s*(.+?)$/);
				if (match) {
					errors.push(`${match[1]}: ${match[2]}`);
				} else {
					errors.push(line.trim());
				}
			}
		});
	} catch (e) {
		// Ignore if we can't read the file
	}

	return errors;
}

/**
 * Parse simulation log for test results
 * Handles Windows line endings properly
 */
function parseSimulationLogs(logContent: string): {
	errors: string[];
	assertions: string[];
	warnings: string[];
	summary: string;
} {
	const lines = logContent.split("\n").map((l) => l.trim()).filter((l) => l.length > 0);
	const errors: string[] = [];
	const assertions: string[] = [];
	const warnings: string[] = [];

	lines.forEach((line) => {
		// Extract "Note:" lines (test passing messages)
		if (line.includes("Note:")) {
			const match = line.match(/Note:\s*(.+)$/);
			if (match) {
				const noteContent = match[1].trim();
				if (noteContent) {
					assertions.push(noteContent);
				}
			}
		}

		// Extract "Error:" lines (failed assertions - severity error)
		if (line.includes("Error:") && !line.match(/^\[/) && !line.match(/^INFO:/)) {
			const match = line.match(/Error:\s*(.+)$/);
			if (match) {
				const errContent = match[1].trim();
				if (errContent && errContent.length > 0 && !errContent.match(/severity/i)) {
					errors.push(`ASSERTION FAILED: ${errContent}`);
				}
			}
		}
	});

	let summary = `Simulation completed. `;
	summary += errors.length > 0 ? `${errors.length} errors, ` : "No errors, ";
	summary += warnings.length > 0 ? `${warnings.length} warnings, ` : "no warnings, ";
	summary += `${assertions.length} assertions/reports detected.`;

	return { errors, assertions, warnings, summary };
}

/**
 * Clean old project directory before recompiling
 */
function cleanOldProject(workDir: string, entityName: string): void {
	const projDir = resolve(workDir, `vivado_proj_${entityName}`);
	if (existsSync(projDir)) {
		try {
			rmSync(projDir, { recursive: true, force: true });
		} catch (e) {
			// Directory might be locked, that's okay - Vivado will overwrite with -force
		}
	}
}

/**
 * Run a VHDL testbench simulation
 */
function runTestbench(testbenchPath: string, sourceFiles: string[], cwd: string): SimulationResult {
	const startTime = Date.now();
	const workDir = resolve(cwd, WORK_DIR);
	const logsDir = resolve(workDir, "logs");

	try {
		if (!existsSync(workDir)) mkdirSync(workDir, { recursive: true });
		if (!existsSync(logsDir)) mkdirSync(logsDir, { recursive: true });

		const entityName = extractEntityName(testbenchPath) || "tb";

		// Clean old project first
		cleanOldProject(workDir, entityName);

		const tclScript = createSimulationTcl(testbenchPath, sourceFiles, workDir, cwd);
		const tclFile = resolve(workDir, "sim.tcl");
		writeFileSync(tclFile, tclScript);

		const vivadoExe = resolve(VIVADO_BIN, "vivado.bat");
		if (!existsSync(vivadoExe)) {
			return {
				success: false,
				testbench: require("node:path").basename(testbenchPath),
				duration: Date.now() - startTime,
				output: "",
				errors: [`Vivado executable not found at: ${vivadoExe}`],
				assertions: [],
				warnings: [],
				logsDir,
				compilationErrors: [`VIVADO_NOT_FOUND: ${vivadoExe}`],
			};
		}

		// Run Vivado
		let vivadoOutput = "";
		try {
			const command = `"${vivadoExe}" -mode batch -source "${tclFile}"`;
			const output = execSync(command, {
				cwd,
				timeout: 60000,
				maxBuffer: 10 * 1024 * 1024,
				encoding: "utf-8",
			});
			vivadoOutput = output;
		} catch (error: any) {
			vivadoOutput = error.stdout || "";
			if (error.stderr) vivadoOutput += "\n" + error.stderr;
		}

		// Save Vivado output
		const vivadoLogFile = resolve(logsDir, `${entityName}_vivado.log`);
		writeFileSync(vivadoLogFile, vivadoOutput);

		// Check for compilation errors
		const compilationErrors = readCompilationErrors(workDir, entityName);

		// If compilation failed, return early with those errors
		if (compilationErrors.length > 0) {
			return {
				success: false,
				testbench: require("node:path").basename(testbenchPath),
				duration: Date.now() - startTime,
				output: `Compilation failed with ${compilationErrors.length} error(s)`,
				errors: compilationErrors,
				assertions: [],
				warnings: [],
				logsDir,
				compilationErrors,
			};
		}

		// Try to read xsim simulation log
		const xsimLogPath = resolve(workDir, `vivado_proj_${entityName}/sim_proj_${entityName}.sim/sim_1/behav/xsim/simulate.log`);
		let simulateLogContent = "";

		if (existsSync(xsimLogPath)) {
			try {
				simulateLogContent = readFileSync(xsimLogPath, "utf-8");
			} catch (e) {
				// Continue with empty content
			}
		}

		// Save simulation output
		const simLogFile = resolve(logsDir, `${entityName}.log`);
		writeFileSync(simLogFile, simulateLogContent);

		// Parse results
		const { errors, assertions, warnings, summary } = parseSimulationLogs(simulateLogContent);

		// Determine success
		const success = assertions.length > 0 && errors.length === 0;

		return {
			success,
			testbench: require("node:path").basename(testbenchPath),
			duration: Date.now() - startTime,
			output: summary,
			errors,
			assertions,
			warnings,
			logsDir,
		};
	} catch (error) {
		return {
			success: false,
			testbench: require("node:path").basename(testbenchPath),
			duration: Date.now() - startTime,
			output: `Exception: ${error instanceof Error ? error.message : String(error)}`,
			errors: [error instanceof Error ? error.message : String(error)],
			assertions: [],
			warnings: [],
			logsDir,
		};
	}
}

/**
 * Format results for display
 */
function formatResults(result: SimulationResult): string {
	const lines = [
		"",
		"═══════════════════════════════════════════════════════════════",
		`TESTBENCH: ${result.testbench}`,
		`STATUS: ${result.success ? "✓ PASSED" : "✗ FAILED"}`,
		`DURATION: ${result.duration}ms`,
		"═══════════════════════════════════════════════════════════════",
		"",
		"SIMULATION SUMMARY:",
		result.output,
		"",
	];

	if (result.compilationErrors && result.compilationErrors.length > 0) {
		lines.push("COMPILATION ERRORS:");
		result.compilationErrors.slice(0, 20).forEach((e) => lines.push(`  ✗ ${e}`));
		if (result.compilationErrors.length > 20) {
			lines.push(`  ... and ${result.compilationErrors.length - 20} more errors`);
		}
		lines.push("");
	}

	if (result.assertions.length > 0) {
		lines.push("ASSERTIONS & REPORTS:");
		result.assertions.slice(0, 20).forEach((a) => lines.push(`  • ${a}`));
		if (result.assertions.length > 20) lines.push(`  ... and ${result.assertions.length - 20} more`);
		lines.push("");
	}

	if (result.warnings.length > 0) {
		lines.push("WARNINGS:");
		result.warnings.slice(0, 10).forEach((w) => lines.push(`  ⚠ ${w}`));
		if (result.warnings.length > 10) lines.push(`  ... and ${result.warnings.length - 10} more`);
		lines.push("");
	}

	if (result.errors.length > 0) {
		lines.push("ERRORS:");
		result.errors.slice(0, 15).forEach((e) => lines.push(`  ✗ ${e}`));
		if (result.errors.length > 15) lines.push(`  ... and ${result.errors.length - 15} more`);
		lines.push("");
	}

	lines.push(`LOGS DIRECTORY: ${result.logsDir}`);
	lines.push("═══════════════════════════════════════════════════════════════");
	lines.push("");

	return lines.join("\n");
}

export default function (pi: ExtensionAPI) {
	pi.registerTool({
		name: "list_testbenches",
		label: "List Testbenches",
		description: "List all available VHDL testbenches in the project",
		promptSnippet: "Find and list all VHDL testbench files in the project",
		promptGuidelines: ["Use list_testbenches to discover available testbenches before running them."],
		parameters: Type.Object({}),
		async execute(_toolCallId, _params, _signal, onUpdate, ctx) {
			try {
				const testbenches = findTestbenches(ctx.cwd);
				if (testbenches.length === 0) {
					return { content: [{ type: "text", text: `No VHDL testbenches found in ${TESTBENCH_DIR}/` }], details: { count: 0, testbenches: [] } };
				}
				const list = testbenches.map((tb, i) => `${i + 1}. ${tb.name} (${tb.size} bytes)${tb.hasAssertions ? " [has assertions]" : ""}`).join("\n");
				return { content: [{ type: "text", text: `Found ${testbenches.length} testbench(es):\n\n${list}` }], details: { count: testbenches.length, testbenches: testbenches.map((tb) => ({ name: tb.name, size: tb.size, hasAssertions: tb.hasAssertions })) } };
			} catch (error) {
				return { content: [{ type: "text", text: `Error listing testbenches: ${error instanceof Error ? error.message : String(error)}` }], details: { error: String(error) } };
			}
		},
	});

	pi.registerTool({
		name: "run_testbench",
		label: "Run Testbench",
		description: "Run a VHDL testbench and analyze the results",
		promptSnippet: "Run a VHDL testbench by name and display simulation results, assertions, and any errors",
		promptGuidelines: ["Use run_testbench to execute VHDL testbenches and verify functionality.", "Results include: simulation status, assertions/reports, warnings, errors, and compilation errors.", "If you don't know the testbench name, first use list_testbenches."],
		parameters: Type.Object({
			testbench_name: Type.String({ description: "Name of the testbench file (e.g., 'counter_tb.vhd') or partial name" }),
			timeout_seconds: Type.Optional(Type.Number({ description: "Simulation timeout in seconds (default: 60)", minimum: 10, maximum: 600 })),
		}),
		async execute(_toolCallId, params, _signal, onUpdate, ctx) {
			try {
				onUpdate?.({ content: [{ type: "text", text: `Searching for testbench: ${params.testbench_name}...` }] });
				const testbenches = findTestbenches(ctx.cwd);
				const matching = testbenches.filter((tb) => tb.name.toLowerCase().includes(params.testbench_name.toLowerCase()));

				if (matching.length === 0) {
					return { content: [{ type: "text", text: `No testbench found matching: "${params.testbench_name}"\n\nAvailable testbenches:\n${testbenches.map((tb) => `  • ${tb.name}`).join("\n")}` }], details: { error: "testbench_not_found", searched: params.testbench_name, available: testbenches.map((tb) => tb.name) } };
				}

				if (matching.length > 1) {
					return { content: [{ type: "text", text: `Multiple testbenches match "${params.testbench_name}":\n${matching.map((tb) => `  • ${tb.name}`).join("\n")}\n\nPlease be more specific.` }], details: { error: "multiple_matches", matches: matching.map((tb) => tb.name) } };
				}

				const testbench = matching[0];
				onUpdate?.({ content: [{ type: "text", text: `Found: ${testbench.name}\nCompiling and running simulation...` }] });

				const sourceFiles = findSourceFiles(ctx.cwd);
				const result = runTestbench(testbench.path, sourceFiles, ctx.cwd);
				const formattedResults = formatResults(result);

				return { content: [{ type: "text", text: formattedResults }], details: { success: result.success, testbench: result.testbench, duration_ms: result.duration, error_count: result.errors.length, warning_count: result.warnings.length, assertion_count: result.assertions.length, compilation_error_count: result.compilationErrors?.length || 0, logs_dir: result.logsDir } };
			} catch (error) {
				return { content: [{ type: "text", text: `Error running testbench: ${error instanceof Error ? error.message : String(error)}` }], details: { error: String(error) } };
			}
		},
	});

	pi.registerTool({
		name: "run_all_testbenches",
		label: "Run All Testbenches",
		description: "Run all VHDL testbenches in the project and generate a summary report",
		promptSnippet: "Run all VHDL testbenches and provide a comprehensive test report",
		promptGuidelines: ["Use run_all_testbenches for regression testing and to verify overall project health.", "Use it sparingly during development due to longer execution time."],
		parameters: Type.Object({ stop_on_failure: Type.Optional(Type.Boolean({ description: "Stop running testbenches on first failure (default: false)" })) }),
		async execute(_toolCallId, params, _signal, onUpdate, ctx) {
			try {
				const testbenches = findTestbenches(ctx.cwd);
				if (testbenches.length === 0) {
					return { content: [{ type: "text", text: `No testbenches found in ${TESTBENCH_DIR}/ directory.` }], details: { count: 0, results: [] } };
				}

				onUpdate?.({ content: [{ type: "text", text: `Running ${testbenches.length} testbench(es)...\n\n0/${testbenches.length} completed` }] });

				const sourceFiles = findSourceFiles(ctx.cwd);
				const results: SimulationResult[] = [];
				let passed = 0;
				let failed = 0;

				for (let i = 0; i < testbenches.length; i++) {
					const tb = testbenches[i];
					onUpdate?.({ content: [{ type: "text", text: `Running ${tb.name}... (${i + 1}/${testbenches.length})` }] });
					const result = runTestbench(tb.path, sourceFiles, ctx.cwd);
					results.push(result);

					if (result.success) {
						passed++;
					} else {
						failed++;
						if (params.stop_on_failure) break;
					}
				}

				const summary = [
					"",
					"═══════════════════════════════════════════════════════════════",
					"TEST SUMMARY REPORT",
					"═══════════════════════════════════════════════════════════════",
					"",
					`Total Testbenches: ${results.length}`,
					`Passed: ${passed} ✓`,
					`Failed: ${failed} ✗`,
					`Success Rate: ${((passed / results.length) * 100).toFixed(1)}%`,
					"",
					"DETAILED RESULTS:",
					...results.map((r, i) => `${i + 1}. ${r.testbench} - ${r.success ? "✓ PASSED" : "✗ FAILED"} (${r.duration}ms, ${r.errors.length} errors, ${r.compilationErrors?.length || 0} compilation errors)`),
					"",
					"═══════════════════════════════════════════════════════════════",
					"",
				].join("\n");

				return {
					content: [{ type: "text", text: summary }],
					details: {
						total: results.length,
						passed,
						failed,
						success_rate: (passed / results.length) * 100,
						results: results.map((r) => ({ testbench: r.testbench, success: r.success, duration_ms: r.duration, errors: r.errors.length, warnings: r.warnings.length, assertions: r.assertions.length, compilation_errors: r.compilationErrors?.length || 0 })),
					},
				};
			} catch (error) {
				return { content: [{ type: "text", text: `Error running testbenches: ${error instanceof Error ? error.message : String(error)}` }], details: { error: String(error) } };
			}
		},
	});

	pi.on("session_start", async (_event, ctx) => {
		if (!existsSync(resolve(VIVADO_BIN, "vivado.bat"))) {
			ctx.ui.notify(`⚠ Vivado not found at: ${VIVADO_BIN}\nSet VIVADO_BIN environment variable if different.`, "warning");
		} else {
			ctx.ui.notify("✓ Vivado Testbench Extension loaded", "info");
		}
	});
}
