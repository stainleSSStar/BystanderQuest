# BystanderQuest

## Wspolne pryzmatyczne motywy okien

Trzy identyczne motywy sa dostepne we wszystkich osmiu dodatkach Bystander: **Pryzmat: Aurora**, **Pryzmat: Orbity**, **Pryzmat: Fala**. Maja zaokraglone wielokolorowe ramki, gladkie ciemne tlo i pasujace panele konfiguracji, menu, przyciski, pola oraz przelaczniki.

Wybor: `/bquest -> Motyw`. Pierwsze trzy klikniecia po klasycznym motywie wybieraja Aurore, Orbity i Fale. Lacznie jest 49 motywow; poprzednie pozostaly dostepne. Kazdy addon zapisuje wybor osobno: ustaw te sama nazwe w pozostalych, aby ujednolicic UI. Po podmianie folderow uruchom klienta gry od nowa, aby wczytal nowe tekstury.

[Podglad trzech motywow okien](docs/prism-windows.png), renderowany poza gra z prawdziwych ramek dodatku. Testy funkcjonalne i `python tests/test_prism_windows.py` sprawdzaja implementacje; wyglad w kliencie gry wymaga jeszcze oceny. `python tools/preview_prism_windows.py` odswieza podglad.

Polski dodatek do **World of Warcraft Wrath of the Lich King 3.3.5a** (build 12340). Rozpoznaje klase, rase, frakcje i poziom postaci. Pokazuje zadania klasowe, powiazane umiejetnosci i rangi dostepne u trenerow. Obsluguje wszystkie 10 klas.

![Podglad okna](docs/podglad.png)

**[Pobierz dodatek z najnowszego wydania](https://github.com/stainleSSStar/BystanderQuest/releases/latest)** / [Pelna instrukcja](BystanderQuest/Instrukcja.txt) / [Kod Lua](BystanderQuest)

## Instalacja

1. Zamknij gre. W sekcji **Assets** wybierz paczke z numerem wersji i koncowka `-3.3.5a.zip`.
2. Wypakuj folder `BystanderQuest` do `Interface/AddOns` w katalogu gry. Przy aktualizacji zastap stary folder.
3. Sprawdz, czy plik `Interface/AddOns/BystanderQuest/BystanderQuest.toc` jest w tym miejscu. Dodatkowy poziom katalogu uniemozliwi grze wczytanie dodatku.
4. Wlacz dodatek na ekranie wyboru postaci. Po zalogowaniu wpisz `/klasa` lub kliknij ksiazke przy minimapie.

Jesli pobierasz cale repozytorium przez **Code -> Download ZIP**, skopiuj do gry tylko wewnetrzny folder [BystanderQuest](BystanderQuest) zawierajacy plik `.toc`.

## Przejscie z ClassQuestsPL

Dodatek nazywal sie wczesniej **ClassQuestsPL**. Aby zachowac reczne zaznaczenia, polozenie ikony i ustawienie raportu, wgraj BystanderQuest obok starego folderu, zaloguj kazda postac raz z oboma dodatkami wlaczonymi i wyloguj ja normalnie. Potem usun folder `ClassQuestsPL`. Jesli nie zalezy ci na tych ustawieniach, usun go od razu. Historia zadan i umiejetnosci pochodzi z gry, wiec niczego z niej nie stracisz.

## Pierwsze sprawdzenie

| Komenda | Co zobaczysz |
| --- | --- |
| `/klasa`, `/cqpl` lub `/bquest` | Okno dodatku |
| `/klasa braki` | Zalegle zadania i umiejetnosci dla poziomu postaci |
| `/klasa zadania` | Wybrana sciezke zadan, w tym oddane i przyszle etapy |
| `/klasa skille` | Umiejetnosci powiazane z zadaniami |
| `/klasa trener` | Dostepne rangi i wymagania trenerow klasowych oraz trenerow portali |
| `/klasa start` | Umiejetnosci startowe |
| `/klasa inne` | Opcjonalne serie dla ciebie, zadania innych ras, zadania niedostepne, ksiegi i wierzchowce klasowe |
| `/klasa bron` | Znane i brakujace typy broni oraz mistrzow broni twojej frakcji |
| `/klasa raport` | Podsumowanie na wlasnym czacie |
| `/klasa odswiez` | Ponowny odczyt ksiegi, dziennika i historii zadan |

Na wojowniku wpisz `/klasa skille`, wybierz "Cala lista" i wyszukaj `#1719`. Zobaczysz **Berserker Stance** oraz **Intercept**. W zakladce "Zadania" wyszukaj `#2458`, aby odnalezc zadanie **The Affray**. Najedz na wynik, aby zobaczyc szczegoly.

Dodatek sprawdza historie zadan i znajomosc umiejetnosci osobno. "Brak wpisu" oznacza, ze serwer nie potwierdzil oddania zadania. Znak `?` wskazuje na brak danych do obliczenia wyniku. Poczekaj na wczytanie postaci, rozwin dziennik i uzyj `/klasa odswiez`.

## Serie zadan

W `/klasa zadania` i `/klasa inne` zadania sa ulozone w serie, jedno po drugim. Kliknij serie, aby ja rozwinac. Zobaczysz ponumerowane kroki, **START**, **KONIEC** oraz NPC, u ktorych zaczynasz i oddajesz kazde zadanie.

| Dzial | Co oznacza |
| --- | --- |
| **Do zrobienia teraz** | Seria twojej rasy i klasy, ktora pominales albo jestes w trakcie |
| **Czeka na ciebie pozniej** | Niczego nie pominales, brakuje ci poziomu albo Riding |
| **Ukonczone** | Masz to za soba |
| **Dla ciebie / ...** | Opcjonalne zadania, ksiegi i dodatki, poza licznikiem brakow |
| **Nie dla ciebie / inne rasy** | Zadania innych ras i drugiej frakcji, z twoim odpowiednikiem, jesli istnieje |
| **Niedostepne w 3.3.5a** | Zadania archiwalne, nie szukaj ich w grze |

## Mistrzowie broni

Wpisz **/klasa bron** i wybierz **Tylko braki**. Po najechaniu na bron zobaczysz imiona mistrzow, miasta, wspolrzedne i podstawowy koszt nauki. Mozesz wyszukac nazwe broni po polsku lub angielsku, miasto, mistrza, ID czaru albo ID bieglosci.

**Bron 8/14** oznacza, ze postac zna osiem z czternastu typow broni dostepnych dla jej klasy. Wyuczona bron z biegloscia 1/400 liczy sie jako znana. Poziom bieglosci widac, gdy klient udostepnia go w liscie umiejetnosci. Jesli widzisz "Nieznany", rozwin Weapon Skills w oknie umiejetnosci (K) i wpisz **/klasa odswiez**.

Zakladka obejmuje oferte 11 mistrzow broni. Wands, Unarmed, tarcze i Dual Wield sa poza ich oferta. Sama bieglosc Unarmed nie potwierdza znajomosci Fist Weapons, dlatego dodatek sprawdza kolor typu broni w opisie broni piesciowej. Licznik broni jest niezalezny od licznika umiejetnosci klasy.

## Pole do zaznaczenia

**Fist Weapons**, **Dual Talent Specialization** i **Thistle Tea** (przepis lotrzyka) dodatek sprawdza sam. Gdy gra ich nie potwierdza, w wierszu jest pole. Zaznacz je, jesli masz to na tej postaci. Wpis dostanie stan "Znana", a bron wejdzie do licznika. Zapis jest osobny dla kazdej postaci, a ponowne klikniecie go cofa.

## Riding i wierzchowce

Riding liczy sie do brakow na kazdej postaci. W `/klasa trener` widac piec stopni nauki z cena podstawowa i trenerem twojej rasy lub frakcji:

| Stopien | Poziom | Cena | Wymaga |
| --- | --- | --- | --- |
| Apprentice Riding (#33388) | 20 | 4 g | |
| Journeyman Riding (#33391) | 40 | 50 g | Apprentice |
| Expert Riding (#34090) | 60 | 250 g | Journeyman |
| Artisan Riding (#34091) | 70 | 5000 g | Expert |
| Cold Weather Flying (#54197) | 77 | 1000 g | Expert |

W `/klasa zadania` sa serie **Nauka jazdy** (Learn to Ride, pamflet przychodzi poczta na poziomie 20) i **Nauka latania** (Learning to Fly, poziom 70). Zadania prowadza do trenera, ale nie sa warunkiem nauki. Gdy znasz juz dany stopien, nie licza sie do brakow. Rycerz smierci jezdzi od poczatku, wiec widzi stopnie od Expert Riding.

Wyzszy stopien Riding potwierdza nizszy. Jesli dodatek nie wykryl posiadanego Riding, rozwin liste umiejetnosci (K) i wpisz `/klasa odswiez`.

W `/klasa inne` sa opcjonalne wierzchowce od sprzedawcow: **Argent Charger** dla paladyna i **Winged Steed of the Ebon Blade** dla rycerza smierci. Nie wplywaja na licznik brakow.

## Pancerz i zdolnosci pasywne

Od wersji 1.2.26 wszystkie pliki dodatku uzywaja ASCII, aby komunikaty byly czytelne na klientach z ograniczonym zestawem znakow. Wyszukiwarka nadal przyjmuje polskie znaki.

Wpisz `/klasa trener` i wybierz "Cala lista". Na wojowniku lub paladynie wyszukaj **Plate Armor** (#750), a na lowcy lub szamanie **Mail Armor** (#8737). Dodatek sprawdza rowniez nazwy pasywnych umiejetnosci w ksiedze postaci. Dla tych dwoch typow pancerza dodatkowe potwierdzenie moze pochodzic z listy wyuczonych umiejetnosci lub z zalozonego pancerza. Najedz na wpis, aby sprawdzic szczegoly.

## Zmiany w 1.6.0

- Nowa nazwa: BystanderQuest (wczesniej ClassQuestsPL). Komendy `/klasa` i `/cqpl` dzialaja jak dotad, doszla `/bquest`.
- Nowy wyglad okna: ciemna stal z czerwona krawedzia, taki sam jak w pozostalych dodatkach Bystander. Dane i dzialanie bez zmian.
- Nazwa na liscie AddOns jest czerwono-zlota.

## Zmiany w 1.5.0

- Fist Weapons: wykrywanie z opisu broni, bo gra nie pokazuje tej bieglosci na liscie umiejetnosci.
- Thistle Tea: odczyt z listy przepisow Cooking.
- Pole do recznego zaznaczenia dla Fist Weapons, Thistle Tea i Dual Talent Specialization.

## Zmiany w 1.4.0

- Riding dla kazdej klasy i rasy: piec stopni nauki z poziomem, cena i trenerami. Brakujacy stopien liczy sie do brakow.
- Zadania Riding: "Learn to Ride" dla 10 ras i "Learning to Fly" dla obu frakcji.

## Zmiany w 1.3.2

- Ikony na liscie nie powielaja sie po przewijaniu i zmianie zakladki.

## Zmiany w 1.3.1

- Seria z obowiazkowym wprowadzeniem wskazuje je jako nastepny krok, np. Speak with Jennea przed Mirror Lake (mag, warlock, wojownik Hordy).
- Krok, ktory mozesz teraz zrobic, ma stan "Do zrobienia".
- Skrocono za dlugie wiersze. Pelne miejsca sa po najechaniu.

## Zmiany w 1.3.0

- Zadania sa ulozone w rozwijane serie z poczatkiem, koncem i nastepnym krokiem.
- Zakladka "Pozostale" oddziela zadania dla ciebie od zadan innych ras i niedostepnych.
- Dodano NPC, u ktorych oddaje sie zadania.
- Dodano Dual Talent Specialization jako opcje od poziomu 40.
- Porownano wszystkie zadania klasowe, oferte trenerow i ksiegi z aktualna baza AzerothCore. Nie brakowalo zadnego dostepnego zadania ani rangi.

## Zmiany w 1.2.28

- Dodano Apprentice Riding dla paladyna i warlocka oraz Expert Riding dla druida.
- Paladyn nie widzi juz jako zaleglych zadan #1642 i #1646, gdy nastepny etap (#1643 lub #1647) jest w dzienniku albo oddany.
- Dodano dwa opcjonalne wierzchowce klasowe w zakladce "Pozostale".
- Poprawiono zleceniodawce, frakcje, wymaganie i typ zadania szamana #7669.

## Kod i testy

Pliki w [BystanderQuest](BystanderQuest) sa gotowe do uruchomienia w grze bez kompilacji i dodatkowych bibliotek.

| Plik | Rola |
| --- | --- |
| [BystanderQuest.toc](BystanderQuest/BystanderQuest.toc) | Wersja interfejsu, ustawienia postaci i kolejnosc ladowania |
| [Data.lua](BystanderQuest/Data.lua) | Baza zadan, NPC, zaklec i rang |
| [Ends.lua](BystanderQuest/Ends.lua) | NPC, u ktorych oddaje sie zadania |
| [Riding.lua](BystanderQuest/Riding.lua) | Stopnie Riding, trenerzy i zadania dla ras |
| [Evidence.lua](BystanderQuest/Evidence.lua) | Wykrywanie Fist Weapons, Thistle Tea i Dual Spec, reczne zaznaczenia |
| [Audit.lua](BystanderQuest/Audit.lua) | Dobor sciezki postaci, wykrywanie brakow i liczniki |
| [Chains.lua](BystanderQuest/Chains.lua) | Serie zadan, kolejnosc krokow i podzial wedlug ras |
| [Weapons.lua](BystanderQuest/Weapons.lua) | Bieglosci, mistrzowie broni i dostepnosc dla klas |
| [Metal.lua](BystanderQuest/Metal.lua) | Wspolny wyglad okien dodatkow Bystander |
| [Window.lua](BystanderQuest/Window.lua) | Okno, wyszukiwanie i podpowiedzi |
| [Events.lua](BystanderQuest/Events.lua) | Zdarzenia gry, historia zadan i komendy |

Uruchom [testy](tests/test.lua) w glownym katalogu repozytorium, uzywajac interpretera Lua 5.1.

```sh
lua5.1 tests/test.lua     # po kolei, ponad minute
python tests/run.py       # to samo w kilku procesach naraz (pip install lupa)
python tools/preview.py   # rysuje docs/podglad.png
```

Testy symuluja API gry. Dane opieraja sie na [AzerothCore](https://github.com/azerothcore/azerothcore-wotlk). Serwery prywatne moga zmieniac nagrody, wymagania i sposob udostepniania historii. Wersja 1.6.0 przeszla testy w Lua 5.1. Dzialanie w kliencie 3.3.5a wymaga potwierdzenia w grze.

## Licencja i zrodla

[GNU GPL v2](LICENSE.txt). Zrodla danych, informacje o autorach AzerothCore i opis wyjatkow znajduja sie w [instrukcji](BystanderQuest/Instrukcja.txt). World of Warcraft jest znakiem towarowym Blizzard Entertainment.

## Motywy okien

W opcjach dodatku jest pozycja **Motyw**. Klikniecie przechodzi miedzy 49 motywami okien:
klasyczna stal z czerwienia, 25 neonowych (m.in. Cyjan, Roz, Limonka, Fiolet, Bursztyn, Lod,
Magneta, Szmaragd, Turkus, Lawenda, Slonce, Plomien) oraz 20 cyberowych (Matrix, Terminal,
Glitch, Hologram, VHS, Laser, Chrom, Neon Noir, Firewall, Darknet, Binarny, Arcade, Synteza,
Netrunner, Kwant, Wirus, Protokol, Implant, Nadzor, Piksel). Motyw zmienia tlo okien, ramki,
belke tytulowa, przyciski, pola wyboru i kolor prefiksu czatu; wybor zapisuje sie w ustawieniach.
