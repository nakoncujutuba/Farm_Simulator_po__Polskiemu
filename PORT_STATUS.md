# Farm Simulator XDD — ukończony port Godot 4

Wersja Windows i nadrzędny katalog `assets` są wzorcem tylko do odczytu.
Projekt korzysta z lokalnej kopii tych samych aktywnych grafik i dźwięków.

## Przeniesione

- proceduralna trasa Windows, farma, centrala, sklepy, drzewa i zmiana seedu;
- wszystkie pojazdy i przyczepy z katalogu, maksymalnie trzy aktywne sztuki;
- osobne cargo, szare zaczepy, O/K, masa, moc, podjazdy, poślizg i wheelie;
- farmer, dodatkowe arkusze czynności, pijany chód, baba, zwierzęta i aktorzy trasy;
- pięć alkoholi, Widmark, boosty, NapitY/SzcśćE/‰, sklepy i ekonomia;
- dialog Baby i farmera, polskie OGG, losowe kwestie, radio oraz dźwięki;
- pogoda, proceduralne chmury, pełna animacja słońca, dym i dziesięć desek;
- dostawa 3–2–1–START, premia, rekord, celebracja i nowa mapa;
- pełne menu PL/ENG: gra, ustawienia, pełny ekran, tryb deweloperski,
  zapis/wczytanie lokalne i wyjście;
- zapis stanu świata, ekonomii, farmera, alkoholu, pojazdów, przyczep,
  dostawy, pogody i aktorów trasy;
- sterowanie klawiaturą i dotykowe 1280×720 z wymuszeniem orientacji poziomej;
- presety eksportu Windows oraz Web/GitHub Pages.

## Zgodność z wersją Windows

- nowa gra: $500, 10 win, NapitY 100%, SzcśćE 50% i promile Widmarka;
- miks: otoczenie 60%, radio 21%, głos farmera 90%, Baba o połowę ciszej;
- 12 pojazdów, 6 modeli przyczep, do 5 posiadanych i maksymalnie 3 aktywne;
- ta sama trasa 24 000 px, pozycje sklepów, farma, centrala, ceny,
  sprzedaż pojazdów i pełny cykl dostawy.

## Weryfikacja

`tools/boot_smoke_test.gd` sprawdza scenę, wszystkie warstwy pojazdów, trzy
przyczepy, masę po odpięciu, alkohole, NPC, pogodę, menu, dotyk i deski.
`tools/parity_smoke_test.gd` sprawdza uciąg 3/6/9 t, boosty, O/K, auta,
sekwencję 3–2–1 i animacje operacji przyczep.
`tools/full_port_smoke_test.gd` sprawdza katalog, pozycje trasy i zwierząt,
odstępy drzew, komplet OGG, ekonomię, pełne menu, języki i oba eksporty.
`tools/render_preview.gd` zapisuje kontrolny render 1280×720 do `.godot/preview.png`.

Wszystkie trzy testy przechodzą bez błędów. Gotowe paczki znajdują się w
`export/windows` oraz `export/web`.
