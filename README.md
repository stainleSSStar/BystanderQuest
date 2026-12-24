# ClassQuestsPL

Polski dodatek do **World of Warcraft Wrath of the Lich King 3.3.5a** (build 12340). Rozpoznaje klasę, rasę, frakcję i poziom postaci. Pokazuje zadania klasowe, powiązane umiejętności i rangi dostępne u trenerów. Obsługuje wszystkie 10 klas.

**[Pobierz dodatek z najnowszego wydania](https://github.com/stainleSSStar/ClassQuestsPL/releases/latest)** · [Pełna instrukcja](ClassQuestsPL/Instrukcja.txt) · [Kod Lua](ClassQuestsPL)

## Instalacja

1. Zamknij grę. W sekcji **Assets** wybierz paczkę z numerem wersji i końcówką `-3.3.5a.zip`.
2. Wypakuj folder `ClassQuestsPL` do `Interface/AddOns` w katalogu gry. Przy aktualizacji zastąp stary folder.
3. Sprawdź, czy plik `Interface/AddOns/ClassQuestsPL/ClassQuestsPL.toc` jest w tym miejscu. Dodatkowy poziom katalogu uniemożliwi grze wczytanie dodatku.
4. Włącz dodatek na ekranie wyboru postaci. Po zalogowaniu wpisz `/klasa` lub kliknij książkę przy minimapie.

Jeśli pobierasz całe repozytorium przez **Code → Download ZIP**, skopiuj do gry tylko wewnętrzny folder [ClassQuestsPL](ClassQuestsPL) zawierający plik `.toc`.

## Pierwsze sprawdzenie

| Komenda | Co zobaczysz |
| --- | --- |
| `/klasa` lub `/cqpl` | Okno dodatku |
| `/klasa braki` | Zaległe zadania i umiejętności dla poziomu postaci |
| `/klasa zadania` | Wybraną ścieżkę zadań, w tym oddane i przyszłe etapy |
| `/klasa skille` | Umiejętności powiązane z zadaniami |
| `/klasa trener` | Dostępne rangi i wymagania trenerów klasowych oraz trenerów portali |
| `/klasa start` | Umiejętności startowe |
| `/klasa inne` | Pozostałe warianty, zadania powtarzalne, serie archiwalne i księgi |
| `/klasa raport` | Podsumowanie na własnym czacie |
| `/klasa odswiez` | Ponowny odczyt księgi, dziennika i historii zadań |

Na wojowniku wpisz `/klasa skille`, wybierz „Cała lista” i wyszukaj `#1719`. Zobaczysz **Berserker Stance** oraz **Intercept**. W zakładce „Zadania” wyszukaj `#2458`, aby odnaleźć zadanie **The Affray**. Najedź na wynik, aby zobaczyć szczegóły.

Dodatek sprawdza historię zadań i znajomość umiejętności osobno. „Brak wpisu” oznacza, że serwer nie potwierdził oddania zadania. Znak `?` wskazuje na brak danych do obliczenia wyniku. Poczekaj na wczytanie postaci, rozwiń dziennik i użyj `/klasa odswiez`.

## Kod i testy

Pliki w [ClassQuestsPL](ClassQuestsPL) są gotowe do uruchomienia w grze bez kompilacji i dodatkowych bibliotek.

| Plik | Rola |
| --- | --- |
| [ClassQuestsPL.toc](ClassQuestsPL/ClassQuestsPL.toc) | Wersja interfejsu, ustawienia postaci i kolejność ładowania |
| [Data.lua](ClassQuestsPL/Data.lua) | Baza zadań, NPC, zaklęć i rang |
| [Audit.lua](ClassQuestsPL/Audit.lua) | Dobór ścieżki postaci, wykrywanie braków i liczniki |
| [Window.lua](ClassQuestsPL/Window.lua) | Okno, wyszukiwanie i podpowiedzi |
| [Events.lua](ClassQuestsPL/Events.lua) | Zdarzenia gry, historia zadań i komendy |

Uruchom [testy](tests/test.lua) w głównym katalogu repozytorium, używając interpretera Lua 5.1.

```sh
lua5.1 tests/test.lua
```

Testy symulują API gry. Dane opierają się na [AzerothCore](https://github.com/azerothcore/azerothcore-wotlk). Serwery prywatne mogą zmieniać nagrody, wymagania i sposób udostępniania historii. Wersja 1.2.25 przeszła testy w Lua 5.1.5. Działanie w kliencie 3.3.5a wymaga potwierdzenia w grze.

## Licencja i źródła

[GNU GPL v2](LICENSE.txt). Źródła danych, informacje o autorach AzerothCore i opis wyjątków znajdują się w [instrukcji](ClassQuestsPL/Instrukcja.txt). World of Warcraft jest znakiem towarowym Blizzard Entertainment.
