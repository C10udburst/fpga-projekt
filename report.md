Celem projektu było stworzenie zegara z alarmem. Zegar wyświetla czas w formacie hhmm oraz ma możliwość ustawienia godziny. Alarm można ustawić przechodząc w tryb ustawiania alarmu, ustawiając o której godzinie powinien się włączyć. Alarm ma podłączoną diodę, która miga gdy alarm zostanie uruchomiony, oraz buzzer, który wydaje sygnał dźwiękowy w tym samym momencie. Przyciski do sterowania mają ograniczoną szybkość, aby nie można było zbyt często zmieniać wartości.

Projekt został podzielony na wiele modułów, zebranych w entity Digital_Clock_Top. Moduły znajdują się w plikach o analogicznych nazwach do nazwy modułu.

## Taktowanie
Moduł Tick_Generator służy do generowania sygnałów taktujących o różnych częstotliwościach. Ma on zdefiniowany jeden port wejściowy, przeznaczony na podłączenie sygnału z zegara oraz 3 porty wyjściowe - na częstotliwości 1Hz, 2Hz i 10Hz.

Działanie modułu polega na wykrywaniu zbocza narastającego sygnału zegara i inkrementowaniu licznika. Dla częstotliwości 1Hz odliczanie zeruje się po osiągnięciu 100 000 000, ponieważ zegar na używaniej w laboratorium płytce ma częstotliwość 100MHz. Dla częstotliwości 2Hz i 10Hz odliczanie wykonuje się odpowiednio do wartości 2 razy i 10 razy mniejszej.

Moduł przyjmuje również parametr CLK_FREQ, który definiuje częstotliwość podłączanego zegara. Domyślnie jest to 100MHz.

## Wyświetlacz 7-segmentowy - pojedyncza cyfra
Moduł N7SEG obsługuje wyświetlanie cyfry na wyświetlaczy 7-segmentowym. Na wejściu podawana jest cyfra, którą należy wyświetlić (n_input) oraz flaga pozwalająca na wygaszenie wszystkich segmentów (blank). Proces używa wektorów bitowych, które są przekierowywane na output w zależności jaka cyfra ma być wyświetlona. W procesie, 0 oznacza że segment ma być wygaszony, a 1 gdy ma być zapalony. Wektor ten zostaje zanegowany przed przypisaniem do wyjścia (seven_seg), ponieważ wyświetlacz zamontowany na płytce jest aktywowany stanem niskim.

## Wyświetlacz 7-segmentowy - logika wyświetlania czasu
Moduł DisplayMux4 odpowiada za obsługę wyświetlania czasu na wyświetlaczu. Jako wejścia przyjmuje on sygnał taktujący (clk), 4 cyfry d0-d3 (typu natural od 0 do 9) oraz wektor binarny blank. Wyjścia odpowiadają wejściom wyświetlacza 7-segmentowego - seg jest wektorem binarnym definiujacym które segmenty należy podświetlić, a an jest wektorem binarnym definiującym w którym miejscu wyświeltić daną cyfrę (z 4 dostępnych). Zdefiniowane są też 2 parametry - częstotliwość zegara podłaczonego do clk (CLK_FREQ_HZ) oraz częstotliwość odświeżania wyświetlacza (MUX_HZ).

W module zdefiniowano następujące sygnały:
- current_digit typu natural, przechowujące jaką cyfrę należy wyświetlić
- current_blank typu std_logic, pozwalające wygasić cyfrę
- digit_select typu natural, okreslające która z kolei cyfra jest teraz wyświetlana (np. dziesiątki godzin, jedności godzin itd.)
- mux_cnt typu natural, odliczający do momentu odświeżenia wyświetlacza.

Zdefiniowano również stałą pomocniczą MUX_TICKS, będącą liczbą tiknięć zegara po któ®ej należy odświeżyć wyświetlacz.

W bloku architekture zdefiniowano instancję modułu N7SEG, którego wyjście podłączono do portu seg, a wejścia do sygnałów current_digit i current_blank. Dodatkowo, zaimplementowano 2 procesy:
a) proces zależny od zegara (port clk). Gdy wykryte zostanie zbocze narastające, inkrementowana jest wartość mux_cnt, a gdy ta osiągnie MUX_TICKS, digit_select jest inkrementowany o 1. Gdy digit_select osiągnie wartość 3, przy następnej inkrementacji powraca do wartości 0. W ten sposób osiągnięte jest wyświetlanie kolejnych cyfr na kolejnych częściach wyświetlacza z częstotliwością MUX_HZ.
b) proces zależny od digit_select, d0 do d3 oraz blank. Przypisuje on odpowiednie wartości do current_digit na podstawie wartości digit_select - np. gdy digit_select jest 0, to powinna wyświetlić się cyfra zapisana w d0 itd. Przypisywane są też odpowiednie wartości z wektora blank do current_blank. Do wyjścia an przypisywany jest wektor taki, aby dla każdej wartości digit_select wyświetlana była tylko jedna pozycja na wyświetlaczu, np. dla 0, an przyjmuje wartość "1110", co sprawia że na ostatniej pozycji zostanie wyświetlone current_digit.

## Debouncing
Moduł Debouncer implementuje debouncing. Po każdej zmianie stanu portu wejściowego (btn_in), układ nie zmieni stanu wyjścia przez 20ms (przy taktowaniu 100MHz, dokładnie 2 000 000 cykli). Wartość tę definiuje parametr STABLE_CYCLES. Moduł ten ma 3 porty: clk jako zegar, btn_in jako sygnał z przycisku, btn_out jako wyjściowy (przetworzony) sygnał z przycisku.
Poniżej opis wykorzystanych sygnałów w tym module:
- state - aktualna wartość sygnału wyjsciowego (czy przycisk jest wciśnięty czy nie)
- sync0 - aktualna wartość sygnału wejściowego (to co faktycznie wysyła podłączony przycisk)
- sync1 - stara wartość sync0
- counter - sygnał typu natural odliczający cykle od 0 do STABLE_CYCLES

Implementacja składa się podłączenia sygnału state do btn_out oraz procesu zależnego od clk. Proces ten zapisuje w sync0 nową (aktualną) wartość z btn_in oraz przechowuje starą wartość sync0 (a zatem też starą wartość btn_in) w sync1. Jeśli wartość sync1 różni się od state, to następuje odliczanie do wartości STABLE_CYCLES-1, po którym state przyjmie wartość sync1, a counter wyzeruje się. Jeśli natomiast wartość sync1 nie różni się od state - wyjście nie jest zmieniane, a counter jest zerowany, na wypadek gdyby wystąpiły drgania sygnału wejściowego krótsze niż 20ms i odliczanie zostało rozpoczęte bez potrzeby.

## Rate-limiting
Moduł Button_Rate_Limiter pozwala na ograniczenie wysyłanych sygnałów z przycisku tak, że przy przytrzymaniu przycisku wysyłany będzie sygnał pulsujacy co sekundę. Jest to dodatkowe filtrowanie sygnału z przycisku po zaaplikowaniu debouncingu.

Implementacja wykorzystuje 2 stany - IDLE gdy przycisk nie jest przytrzymany, oraz AFTER_PULSE w przeciwnym wypadku. W obu stanach wysyłany jest sygnał na wyjście jeśli na wejściu btn_in jest stan wysoki, ale w stanie AFTER_PULSE sygnał na wyjście jest wysyłany tylko co sekundę.

## Sterowanie trybami
Układ działa w trzech trybach:
- tryb normalny, w którym wyświetla czas,
- tryb ustawiania czasu, pozwalający na przestawienie godziny zegara,
- tryb ustawiania alarmu, pozwalający ustawić po jakim czasie alarm się włączy.

Moduł Main_FSM przyjmuje na wejściu sygnał z zegara (clk) oraz sygnał z przycisku do zmiany trybu (btn_mode), a na wyjściu daje sygnał odpowiadający aktualnie wybranemu trybowi (mode). Zdefiniowano również sygnał btn_prev, przechowujący poprzedni stan portu btn_mode. Sygnał current_mode przechowuje aktualny tryb w postaci wektora bitowego o długości 2 i jest podłączony do wyjścia mode.
Implementacja składa się z prcesu zależącego od zegara, który gdy wykryje zmianę sygnału btn_mode z 0 na 1, przełącza current_mode na następny (po kolei 00, 01, 10).

## Display_Formatter
Moduł ten odpowiada za odpowiednie przekierowanie wejścia na wyjście w zależności od trybu. Jako wejście przyjmuje on aktualny czas w postaci 4 cyfr, aktualny czas alarmu w tej samej postaci, tryb (mode), zegar (clk) oraz zegar o częstotliwości 2Hz (tick_2Hz).

Zachowanie jest zaimplementowane za pomocą procesu, który reaguje na tyknięcia zegara. Jeśli aktualny tryb to ustawianie alarmu, to wyświetlany jest czas ustawiony na alarm, oraz ustawiane jest miganie wyświetlacza co 2 sekundy przy użyciu sygnału tick_2Hz. Jeśli natomiast aktualny tryb to ustawianie czasu lub normalny, wyświtlacz nie miga i na wyjścia d0 do d3 przekierowywane są wartości odpowiadające aktualnemu czasowi.

## Odliczanie czasu
Moduł BCD_Counter służy do odliczania minut i godzin. Przyjmuje on sygnał taktujący (clk), sygnał resetujący (reset) oraz sygnał odliczający (en). Jako wyjścia zdefiniowano cyfrę jedności (ones), cyfrę dziesiątek (tens) oraz przeniesienie (carry). Całkowita wartość (w postaci liczby, a nie pojedynczych cyfr) jest reprezentowana przez sygnał val typu natural, ograniczony przez parametr LIMIT (przy jakiej wartości zliczanie ma się zapętlać).

Implementacja składa się z przypisania odpowiednich wartości do tens i ones na podstawie val i procesu. Proces ten co cykl zegara zeruje carry i sprawdza, czy na porcie en jest wartość 1. Jeśli tak, zwiększa val o 1, zerując val po osiągnięciu wartości maksymalnej i ustawiając carry na 1. W ten sposób zrealizowane jest odliczanie minut, a gdy układ doliczy do 60 minut, sygnał z carry idzie do identycznego modułu odpowiadającego za godziny, który wtedy zwiększa liczbę godzin o 1. Na tej same zasadzie zrealizowane jest odliczanie sekund, jednak ono jest zaimplementowane jako proces bezpośrednio w module TOP (Digital_Clock_Top).

## Alarm
Moduł Alarm_Controller steruje zachowaniem alarmu. Przyjmule on dwa stany - IDLE oraz ALARMING. Jako wejścia (poza zegarami) są zdefiniowane porty trigger, określajacy czy alarm powinien się włączyć oraz btn_dismiss, pozwalający wyłączyć alarm. Jako wyjścia zostały zdefiniowane led_blink (podłączony do diody sprawia, ze dioda miga), oraz alarm_active określający, czy alarm jest włączony. Alarm wyłacza się samoistnie po upływie minuty.

Warunek na włączenie alarmu jest podawany z zewnątrz - porównanie godziny alarmu z aktualną jest zaimplementowane w module Digital_Clock_Top.

Początkowo moduł jest w stanie IDLE. Jeśli trigger przyjmie stan wysoki, przejdzie w stan ALARMING i dioda podłączona do led_blink zacznie migać zgodnie z sygnałem podanym na tick_2Hz.

## Buzzer
Dodatkowo został zaimplementowany buzzer, który włącza się razem z alarmem. Jako wejścia są zdefiniowane zegar (clk) oraz flaga czy alarm jest włączony (alarm_active). Wyjściem jest sygnał wysyłany do buzzera, złożony z piezoelektryka. Sygnał ten jest wysyłany z różnymi częstotliwościami, co skutkuje wydawaniem określonych dźwięków.

W tym module zaimplementowano 2 funkcje - note_freq_hz, która zwraca częstotliwości kolejnych dźwięków melodii (w Hz), oraz half_period_cycles, wyznaczająca ile trwa połowa okresu drgania danego dźwięku.

Blok architecture składa się z procesu zależnego od zegara clk, który zmienia nutę co stałą NOTE_CYCLES oraz włącza i wyłącza buzzer co tyle tyknięć, ile wyznacza funkcja half_period_cycles, aby uzyskać zadaną częstotliwość.

## TOP
Moduł Digital_Clock_Top jest głównym modułem projektu i wykorzystuje wszystkie podmoduły, łącząc je w całość. Poza samymi instancjami podmodułów, zawiera proces przekierowujący sygnały sterujace w zależności od trybu do modułów BCD_Counter - sygnały odliczające jeśli ustawiony jest tryb NORMAL, w przeciwnym wypadku sygnały z wejść (przycisków). Jest tam również zdefiniowany proces odliczający sekundy oraz warunek uruchomienia alarmu.

