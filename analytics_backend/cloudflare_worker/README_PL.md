# Anonimowy licznik Farm Simulator XDD

Licznik zapisuje wyłącznie:

- losowy identyfikator instalacji, zahaszowany po stronie serwera,
- platformę (`web`, `android`, `windows` lub `linux`),
- dwuliterowy kod kraju połączenia przekazany przez Cloudflare (np. `PL`),
- numer kompilacji,
- zdarzenia `install`, `session` i `play`.

Kod nie pobiera nazwy gracza, adresu e-mail, GPS ani identyfikatora sprzętu.
Adres IP służy Cloudflare do ustalenia kraju, ale nie jest zapisywany w bazie
licznika. Kod `XX` oznacza, że kraju nie udało się ustalić.
„Unikalne osoby” są w praktyce unikalnymi instalacjami: jedna osoba na dwóch
urządzeniach zostanie policzona dwa razy, a wyczyszczenie danych przeglądarki
utworzy nową instalację.

## Jednorazowe wdrożenie

Wymagane są darmowe konto Cloudflare oraz Node.js.

1. Otwórz terminal w tym folderze i zaloguj się:

   `npx wrangler login`

2. Utwórz bazę:

   `npx wrangler d1 create farm-simulator-xdd-counter`

3. Wklej otrzymane `database_id` do `wrangler.jsonc`.

4. Utwórz tabele:

   `npx wrangler d1 execute farm-simulator-xdd-counter --remote --file=./schema.sql`

   Jeśli baza już istniała przed dodaniem statystyk krajów, zamiast ponownego
   uruchamiania `schema.sql` wykonaj jednorazową migrację:

   `npx wrangler d1 execute farm-simulator-xdd-counter --remote --file=./migrations/0002_add_country.sql`

5. Ustaw trudny, losowy klucz przyjmowania zdarzeń:

   `npx wrangler secret put INGEST_KEY`

6. Wdróż usługę:

   `npx wrangler deploy`

7. W pliku `data/analytics_config.json` ustaw:

   - `enabled` na `true`,
   - `endpoint` na adres pokazany przez Wrangler, bez końcowego ukośnika,
   - `project_key` na tę samą wartość co `INGEST_KEY`.

Po ponownym eksporcie gry licznik działa na GitHub Pages, Windows i w APK.

## Odczyt

Otwórz w przeglądarce:

`https://ADRES-WORKERA.workers.dev/stats`

Zobaczysz liczbę unikalnych instalacji, sesji, rozpoczętych gier, podział na
platformy i kraje oraz statystyki z ostatnich 30 dni. Pole
`installations_by_country` pokazuje ostatnio rozpoznany kraj danej instalacji,
a `sessions_by_country` liczbę sesji z poszczególnych krajów. Stare rekordy są
widoczne jako `XX`; kraj instalacji uzupełni się przy jej kolejnej sesji.

Klucz w aplikacji ogranicza przypadkowe wysyłanie śmieci, ale nie jest sekretem:
każdy klucz zapisany w grze można odczytać. Publicznego licznika nie należy
traktować jako systemu płatności ani zabezpieczenia licencji.
