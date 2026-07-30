# Anonimowy licznik Farm Simulator XDD

Licznik zapisuje wyłącznie:

- losowy identyfikator instalacji, zahaszowany po stronie serwera,
- platformę (`web`, `android`, `windows` lub `linux`),
- numer kompilacji,
- zdarzenia `install`, `session` i `play`.

Kod nie pobiera nazwy gracza, adresu e-mail, GPS ani identyfikatora sprzętu.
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
platformy oraz statystyki z ostatnich 30 dni.

Klucz w aplikacji ogranicza przypadkowe wysyłanie śmieci, ale nie jest sekretem:
każdy klucz zapisany w grze można odczytać. Publicznego licznika nie należy
traktować jako systemu płatności ani zabezpieczenia licencji.
