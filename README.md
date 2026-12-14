# Biomass — Atari 8-bit / MADS

Wczesna wersja gry **Biomass** — survival horroru reverse na Atari 8-bit.
Gra wymaga systemu PAL. NTSC nie jest obsługiwany ani testowany.
Aktualny build zawiera działający silnik poruszania się po statku, przechodzenia
między modułami, zmiany formy gracza, animacji sprite’a oraz wyświetlania HUD-u.
Warstwa modułów jest jeszcze celowo prosta: wszystkie pomieszczenia korzystają
z tego samego prostokątnego układu ścian, a ich typ jest obecnie pokazywany przede
wszystkim w pasku statusu. Obiekty mają kolizje z graczem i nie zajmują korytarzy
prowadzących do drzwi.

## Jak działa engine

Program jest jednoplikowym silnikiem 6502 w [src/biomass.asm](/home/tomek/projekty/biomass/src/biomass.asm),
linkowanym przez MADS. Po uruchomieniu konfiguruje listę wyświetlania ANTIC,
kolory GTIA, DLI dla paska statusu i DMA player/missile graphics (PMG), a potem
kopiuje charset do pamięci Atari i przygotowuje pierwszą postać.

Układ statku jest opisany przez `RoomMap` (siatka 4×5), `Layout` (przypisanie
modułów) i `ModulePool` (dostępne typy). Mostek, laboratorium i maszynownia
mają stałe miejsca. Pozostałe moduły są przesuwane pseudolosowo na podstawie
zegara `RTCLOK`. W pętli głównej engine
odczytuje joystick i klawisze, czeka na kolejną klatkę, aktualizuje animację
i rysuje sprite’a.

Pokój zajmuje górne 18 wierszy ekranu 40×24. `DrawCurrentRoom` sprawdza sąsiadów
w `RoomMap` i rysuje śluzy tylko przy istniejących sąsiadach. Po przejściu
gracz pojawia się przy przeciwległej krawędzi. Tylko Vorak może korzystać
z wentylacji. Trzy dwukierunkowe kanały łączą VENTILATION z jednym pokojem
w każdym z trzech dolnych rzędów. Do BRIDGE prowadzi wyłącznie śluza.
`ClampPlayer` ogranicza pozycję gracza do
wnętrza pokoju.

Gracz jest renderowany jako dwa nakładające się sprite’y PMG: P0 zawiera korpus,
a P1 detale. `SelectFormSprite` wybiera formę, kierunek i klatkę, a `DrawPlayer`
czyści poprzedni obszar PMG i kopiuje nowy obraz. Formy mają różne wysokości
i prędkości ruchu. Klawisze `+` i `-` przełączają aktualną formę.

Dolna część ekranu jest osobnym obszarem hires. DLI przełącza paletę między
częścią pokoju a separatorem/status barem. HUD zawiera portret, nazwę modułu,
energię, biomasę i nazwę formy.



## Pliki projektu

### Kod i dane assemblera

| Plik | Rola |
|---|---|
| `src/biomass.asm` | Główny engine: inicjalizacja Atari, lista wyświetlania, pętla gry, sterowanie, mapa, pokój, HUD i PMG. |
| `src/assets.asm` | Wygenerowany charset ANTIC mode 4 dla ścian, narożników i drzwi. |
| `src/forms.asm` | Wygenerowane maski P0/P1 dla czterech form, kierunków i sześciu klatek. |
| `src/avatars.asm` | Wygenerowane dane portretów 24×24 używanych w HUD-zie. |
| `src/objects.asm` | Wygenerowana grafika wyposażenia (3×3 glify na obiekt) i jaja Tektona (2×2 glify). |
| `src/font.asm` | Wygenerowany font hires statusu oraz symbole HUD-u. |

### Grafika źródłowa i narzędzia

| Plik | Rola |
|---|---|
| `art/Level.png` | Arkusz glifów mapy: ściany, narożniki i otwarte/zamknięte drzwi. |
| `art/Font.png` | Arkusz znaków fontu używanego przez status bar. |
| `art/Title.png` | Jednobitowa grafika planszy tytułowej. |
| `art/TitleAlienMask.png` | Jednobitowa maska sylwetki obcego wyodrębniona z grafiki tytułowej; źródło nakładki PMG. |
| `art/*_24x24.png` | Jednobitowe portrety czterech form. |
| `art/*_anim.png` | Arkusze animacji form; zawierają kierunki i sześć klatek. |
| `art/Objects.png` | Arkusz 15×17 glifów z wyposażeniem, drugą klatką dysz i jajem Tektona. |
| `art/Enemies.png` | Wspólna głowa, cztery uniformy i dwie wspólne klatki nóg. |
| `art/Landing_human.png`, `art/Landing_alien.png` | Grafiki finałowe 100×100 używane w epilogu. |
| `tools/build.sh` | Konwertuje grafikę i buduje `build/biomass.xex` w MADS. |
| `tools/generate_level.py` | Konwertuje `Level.png` do `src/assets.asm`. |
| `tools/generate_title.py` | Konwertuje `Title.png` do bitmapy ANTIC i listy wyświetlania w `build/title.asm`. |
| `tools/generate_forms.py` | Konwertuje arkusze animacji do danych PMG; magenta oznacza przezroczystość. |
| `tools/generate_avatars.py` | Konwertuje portrety do glifów ANTIC i bitmap HUD-u. |
| `tools/generate_objects.py` | Generuje `Objects.png` i konwertuje go do `src/objects.asm`. |
| `tools/generate_fonts.py` | Konwertuje `Font.png` do `src/font.asm`. |
| `tools/generate_enemies.py` | Generuje grafiki i maski przeciwników w `src/enemy_graphics.asm`. |
| `tools/generate_landing.py` | Generuje bazową grafikę hires oraz skompresowaną różnicę XOR/RLE drugiej grafiki finałowej. |
| `docs/GRAPHICS.md` | Szczegóły trybów ANTIC/GTIA, palety, charsetu, PMG i arkuszy. |

Pliki w `src/` oznaczone jako wygenerowane są artefaktami pośrednimi. Zmiany
wprowadza się w odpowiednim PNG lub skrypcie `tools/generate_*.py`, a potem
odtwarza przez `./tools/build.sh`.

## Budowanie

Wymagany jest assembler [MADS](https://mads.atari8.info/):

```sh
./tools/build.sh
```

Powstanie `build/biomass.xex`, który można uruchomić w Atari800/Altirra.
Testuj w konfiguracji PAL; konfiguracje NTSC nie są obsługiwane ani testowane.

## Sterowanie

- joystick port 1: ruch postaci;
- na planszy tytułowej góra/dół wybiera `START` lub `STORY`, a `FIRE`
  zatwierdza. Historia po angielsku przewija się automatycznie. Po jej końcu
  lub po naciśnięciu `FIRE` wracasz do menu;
- Przytrzymanie `FIRE` przez około 3 sekundy składa jajo Tektona na wolnej
  podłodze pod postacią. Na statku mogą znajdować się trzy jaja jednocześnie.
  Po śmierci gracz odradza się jako Vorak
  w miejscu ostatniego jaja i zużywa je. Śmierć bez jaj kończy grę. Na ekranie
  końcowym `FIRE` wraca do planszy tytułowej;
- Krótkie naciśnięcie `FIRE` atakuje członka załogi bezpośrednio przed
  postacią. Gdy w zasięgu nie ma przeciwnika, Tekton może zainfestować
  wyposażenie mostka z szansą 1/3. Ravager i Gorath mogą uszkadzać
  wyposażenie z szansą odpowiednio 1/10 i 1/3. Silniki są odporne;
- `+` / `-`: zmiana formy. Ewolucja kosztuje 3 punkty biomasy. Zabicie
  członka załogi daje 1 punkt, a limit biomasy wynosi 10;
- `START`: ponowne wygenerowanie układu statku;

Mapa ma 14 prostokątnych modułów: mostek jest samotnie na środku pierwszego rzędu,
niżej znajdują się trzy moduły, a dwa kolejne rzędy wypełniają mapę. Każdy moduł
jest osobnym ekranem 40×24, a typy modułów są przesuwane pseudolosowo na podstawie
zegara Atari. Ponowne naciśnięcie `START` odświeża przypisanie typów i wybiera
nowe połączenia wentylacyjne w tej samej siatce. Każdy z 14 typów modułów
występuje raz. COMMS to pokój łączności, a CRYO zawiera 16 kapsuł.
Po śmierci członka załogi CRYO zużywa jedną kapsułę i wystawia nową postać
tej samej roli. Rozmrażanie następuje 10 sekund po zakończeniu animacji
śmierci, gdy gracza nie ma w CRYO.
Ranny technik lub naukowiec kieruje się do INFIRMARY. Odzyskuje pełne
życie po wejściu do ambulatorium i wyjściu z niego.

Zwycięstwo wymaga trzech jaj jednocześnie na statku, zużycia wszystkich
kapsuł CRYO, śmierci kapitana i infestacji wszystkich trzech urządzeń
na mostku.
