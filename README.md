# Farm Simulator XDD — Godot 4

> **18+ — gra zawiera niecenzuralny język, alkohol oraz treści przeznaczone
> wyłącznie dla dorosłych odbiorców.**

https://nakoncujutuba.github.io/Farm_Simulator_po__Polskiemu/

Niezależny port stabilnej wersji Windows do Godota 4.3. Wersja Java oraz
nadrzędny folder `assets` są wzorcem tylko do odczytu; projekt używa własnej
kopii tych samych aktywnych grafik i dźwięków.

## Uruchomienie

Otwórz `project.godot` w Godot 4.3 i uruchom scenę główną. Gotowy lokalny
eksport znajduje się w:

- `export/windows/Farm_Simulator_XDD_Godot.exe`
- `export/web/index.html` — uruchamiaj przez serwer HTTP, nie bezpośrednio z dysku

## Sterowanie

- `A/D` lub strzałki lewo/prawo — jazda i chodzenie
- `E` — wejście/wyjście z pojazdu
- `L` — ładowanie/rozładowanie zboża
- `P` — picie, `R` — radio, `F` — sklep
- `O` — odczep/podczep ostatnią przyczepę, `K` — długa lina
- `Spacja` lub strzałka w górę — skok; `S` lub strzałka w dół — kucanie
- `Esc` — pełne menu gry

## Testy

Uruchom skrypty z katalogu `tools` przez Godota w trybie bez okna:

- `boot_smoke_test.gd`
- `parity_smoke_test.gd`
- `full_port_smoke_test.gd`

Szczegółowy stan zgodności znajduje się w `PORT_STATUS.md`.

## Anonimowy licznik graczy

Projekt ma wspólny dla wersji WWW, Windows i przyszłego APK licznik:

- unikalnych instalacji,
- uruchomień aplikacji,
- faktycznie rozpoczętych gier,
- krajów połączenia na poziomie dwuliterowego kodu (bez zapisywania adresów IP).

Licznik można wyłączyć w ustawieniach gry. Instrukcja wdrożenia własnego
endpointu Cloudflare Worker + D1 znajduje się w
`analytics_backend/cloudflare_worker/README_PL.md`. Konfiguracja klienta jest w
`data/analytics_config.json`.

„Unikalna instalacja” nie oznacza potwierdzonej osoby. Jedna osoba na dwóch
urządzeniach liczy się podwójnie, a wyczyszczenie danych przeglądarki tworzy nowy
losowy identyfikator.

## Eksport Web

Preset `Web` zachowuje bezstratne tekstury 2D, wyklucza narzędzia, materiały
źródłowe i potwierdzone nieużywane kopie sprite’ów. Radio można przygotować
powtarzalnie poleceniem:

`python tools/optimize_web_audio.py`

Oryginały trafiają do `assets/audio/radio/source` i nie są pakowane do gry.
GitHub Pages przesyła duże pliki `.wasm` i `.pck` z kompresją HTTP gzip, dlatego
nie należy zmieniać nazw plików wygenerowanych przez Godot ani tworzyć obok nich
ręcznie spakowanych kopii bez zmiany konfiguracji serwera.
