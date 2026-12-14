# Grafika wczesnej wersji

Ekran pokoju używa ANTIC mode 4 (cztery kolory znakowe) i własnego
charsetu pod adresem `$A000`. Komórka glifu mode 4 ma 4×8 pikseli. Moduł zajmuje
40×18 znaków. Drzwi mają dwa znaki zarówno w ścianach pionowych, jak i poziomych.
Ściany nie zmieniają jasności między wierszami znaków. Separator pod statkiem
zajmuje jedną linię skanowania. Separator i 32 linie bitmapy statusu używają
ANTIC mode 15. Procedura DLI odczytuje `VCOUNT`, żeby włączyć paletę
monochromatyczną na początku separatora i przywrócić kolory po statusie.
Portret zachowuje bitmapę hires 24×24. Gracze PMG P2 i P3 nadają jej
cielisty odcień, a ich maski obejmują tylko obszar portretu.

Statek składa się z 14 modułów: mostek znajduje się samotnie na środku dziobu,
LAB jest w środkowym module, a ENGINE na dole pośrodku. Pozostałe moduły
zajmują trzy miejsca w drugim rzędzie i po pięć miejsc w dwóch dolnych rzędach.
Przejście przez śluzę przełącza ekran na sąsiedni moduł. Krawędź bez sąsiada
pozostaje pełną ścianą.

Przy zmianie pokoju obraz i HUD wygaszają się do czerni. Nowy pokój jest
rysowany w ciemności, a następnie rozjaśniany. Kroki palety przypadają co dwie
ramki VBI, także przy korzystaniu z wentylacji.

VENTILATION ma trzy dwukierunkowe kanały. Prawe wyjście w górnej ścianie
prowadzi do pokoju w drugim rzędzie, a dwa wyjścia w dolnej ścianie do pokoi
w dwóch dolnych rzędach. Do BRIDGE prowadzi wyłącznie śluza.
Na drugim końcu każdego kanału jest jedno wejście w ścianie naprzeciwko
wejścia w VENTILATION. Wszystkie wejścia zajmują po jednym glifie i omijają
śluzy. Tylko Vorak może przejść kanałem, naciskając joystick w stronę wejścia.
Co osiem ramek procedura VBI podmienia definicję glifu wiatraka w charsecie.

## Paleta GTIA

| Rejestr | Rola |
|---|---|
| `COLPF0` | jasne ściany / akcenty |
| `COLPF1` | biomasa i ikony |
| `COLPF2` | ciemny metal / akcent |
| `COLPF3` | płomienie i odrzuty silników |

Plansza tytułowa wyświetla `art/Title.png` w trybie ANTIC F. Konwerter
`tools/generate_title.py` zapisuje ją jako strumień zero-RLE i rozpakowuje do
współdzielonego bufora przed wyświetleniem. Bitmapa jest umieszczana bez
skalowania nad dwiema opcjami menu w trybie ANTIC 2. Fade in i fade out zmieniają jasność białych
pikseli przez `COLPF1`.

Obrazy finałowe używane przez epilog działają podobnie: `Landing_human.png`
jest przechowywany jako zero-RLE, a `Landing_alien.png` jako XOR/RLE delta.
Oba są rozpakowywane do tego samego bufora obrazu dopiero przed użyciem.

Ekran `STORY` używa trybu ANTIC 2. Rejestr pionowego przewijania przesuwa
tekst o jedną linię skanowania co cztery klatki. Przerwania DLI stopniują
jasność kolejnych rzędów od czerni u dołu przez jasny środek do czerni u góry.

Charset mapy zawiera pusty glif, ściany poziome i pionowe, cztery narożniki oraz
otwarte i zamknięte śluzy w obu orientacjach oraz dwie klatki wiatraka wentylacji.
Edytowalny, indeksowany arkusz 5×3 glifów w czterech odcieniach szarości
znajduje się w `art/Level.png`;
`tools/generate_level.py` tworzy z niego
`src/assets.asm`. Wnętrze modułu jest jednolite, bez tekstury podłogi.
Font statusu jest generowany do `src/font.asm`, niezależnie od charsetu mapy.

Font hires statusu można edytować w `art/Font.png`: siatka ma 6×8 komórek 8×8,
czytanych wierszami. Kolejno zawiera A–Z, 0–9, `! . , ?`, serce, pełny pasek,
znacznik paska i spację; pozostałe komórki są zarezerwowane. Używaj białych
pikseli na czarnym tle. Po zmianie `./tools/build.sh` generuje z niej
`src/font.asm` przez `tools/generate_fonts.py`.

Postać Vorak jest złożona z dwóch nakładających się sprite'ów PMG: korpus używa
`COLPM0`, a detal i żarłoczna szczęka używają `COLPM1`. Tryb multicolor P0/P1
daje cztery stany pikseli: przezroczystość, korpus, detal oraz ich nakładanie.
Oba obszary są czyszczone i rysowane tylko w dwunastu kolejnych scanline'ach.
Szczęka ma cztery klatki animacji ruchu i dwie osobne klatki idle. Zestawy
detalu rozróżniają orientację Voraka: prawo, lewo, góra i dół.

## Obiekty pomieszczeń

`art/Objects.png` jest arkuszem 15×17 glifów ANTIC mode 4. Pierwsze 15 wierszy
zawiera wyposażenie w grupach 3×3 glify (12×24 piksele). Jest po dwa obiekty na
każdy z 12 typów pomieszczeń oraz druga klatka dysz. Lewy dolny róg arkusza
zawiera grafikę jaja Tektona w grupie 2×2 glify (8×16 pikseli).

Podczas `BuildLayout` BRIDGE, LAB i ENGINE trafiają po jednym razie na stałe
miejsca. Pozostałe moduły są przypisywane z osobnej puli.

W standardowym układzie sześć obiektów ma osobne pasy kolumn z odstępem między
nimi. W obrębie każdego pasa pozycja jest losowana u góry lub u dołu pokoju.
Środkowy krzyż pozostaje wolny na dojście do drzwi. Mostek ma stały układ:
wolant jest centralnie, a dwa pulpity stoją po jego lewej i prawej stronie.
ENGINE zajmuje środkowy moduł na rufie. Dysze wypełniają trzy dolne wiersze
na całej szerokości, łącznie z dolną ścianą, a silniki wypełniają trzy wiersze
bezpośrednio nad nimi. Pomarańczowy strumień wylotowy korzysta z `COLPF3`
i przełącza się między dwiema klatkami co osiem ramek przez podmianę
trzech glifów w VBI.

Przy wejściu do pomieszczenia `InstallRoomObjects` kopiuje właściwe 18 glifów
do zarezerwowanego obszaru charsetu. `DrawRoomObjects` używa ich do rysowania
wyposażenia pokoju. Dzięki temu te same numery glifów mogą oznaczać inne obiekty
po przejściu do innego pomieszczenia.

Uszkodzony obiekt ma płomień zajmujący dwie sąsiednie komórki. Co 128 ramek
(około 2,6 s w PAL lub 2,1 s w NTSC) płomień przechodzi na drugą stronę
obiektu i zmienia rząd. VBI przełącza dwie klatki płomienia co osiem ramek.
Grafika łączy się z pikselami sprzętu i korzysta z pomarańczowego koloru
`COLPF3`. Uszkodzenie pozostaje przypisane do obiektu do czasu naprawy lub
ponownego wygenerowania układu statku. Technik dociera do uszkodzonego
sprzętu przez śluzy. Zwykła naprawa trwa 300 ramek
(6 s w PAL lub 5 s w NTSC), a na sprzęcie mruga ikona klucza.
Każde z sześciu uszkodzonych urządzeń w ARMORY zwiększa odstęp między
strzałami o połowę podstawowego odstępu. Każde uszkodzenie w ENGINEERING
wydłuża naprawy o połowę podstawowego czasu. Przy sześciu uszkodzeniach
odstęp i czas naprawy są czterokrotnie dłuższe od bazowych. Zmiany tempa
obejmują trwające przeładowania i naprawy.

Próba wejścia na zwykły obiekt przywraca poprzednią pozycję gracza. W ENGINE
dolna krawędź sprite’a gracza zatrzymuje się na wysokości górnej krawędzi
rzędu silników.

## Przeciwnicy

Arkusz `art/Enemies.png` ma 8×30 pikseli. Od góry zawiera wspólną głowę
(4 wiersze), uniformy Kapitana, Marine’a, Naukowca i Technika (po 5 wierszy)
oraz dwie wspólne klatki nóg (po 3 wiersze). Indeks 0 jest przezroczysty,
a indeksy 1–3 korzystają z palety pomieszczenia. `tools/generate_enemies.py`
tworzy cztery poziome przesunięcia każdej części i jej maski przezroczystości.
Przed rysowaniem silnik uzupełnia bufor wybranego przesunięcia o uniform
postaci i aktualną klatkę nóg. Gotowy sprite ma 8×12 pikseli.
Po śmierci postaci znika głowa. Po sekundzie znika uniform, a po kolejnej
sekundzie nogi, które przez całą animację poruszają się szybciej niż w chodzie.

Silnik składa przeciwników z tłem za pomocą dwóch zestawów glifów i dwóch
buforów ekranu pokoju. Rozkłada pracę na dwie ramki i publikuje gotowy bufor
w VBI. Sterowanie jest odczytywane co ramkę. Każda postać ma własną
pozycję na mapie i zmienia kierunek co pewien czas albo po zetknięciu ze ścianą
lub wyposażeniem. Przeciwnicy i gracz korzystają z tych samych prostokątów
kolizji wyposażenia. Otwarte śluzy prowadzą do sąsiedniego pokoju.

Kapitan i Marine używają pocisków PMG M0 i M1. Kierunek jest ustalany
w chwili strzału, a pocisk znika po trafieniu w ścianę, wyposażenie lub
postać gracza. Trafienie odbiera jedno serce. Po utracie ostatniego serca
gracz odradza się jako Vorak z pełną energią, zużywając ostatnie złożone jajo.
Gdy na statku nie ma jaj, śmierć wygasza obraz i wyświetla na środku ekranu
komunikat „The ship was cleared of the alien infestation!”. Ekran końcowy używa
trybu ANTIC 2 i systemowego fontu Atari. Naciśnięcie `FIRE` wraca do planszy
tytułowej, skąd kolejne naciśnięcie uruchamia nową rozgrywkę. Ponowne
wygenerowanie układu statku usuwa jaja.
