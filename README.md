# Python Script Launcher

Launcher skryptów Pythona dla Linuksa. Dwuklik pliku `.py` otwiera terminal z niebiesko-żółtym logo, informacjami o skrypcie i podsumowaniem wykonania.

- Wersja Pythona oraz nazwa systemu i architektura odczytywane automatycznie.
- Katalog, nazwa pliku i ścieżka używanego interpretera.
- Zielony status powodzenia, czerwony status błędu, kod wyjścia i czas wykonania.
- **Enter** zamyka okno, **spacja** uruchamia skrypt ponownie.
- **Ctrl+C** przerywa skrypt, pozostawiając podsumowanie i możliwość ponownego uruchomienia.
- Jeśli obok skryptu istnieje `.venv/bin/python`, launcher używa tego interpretera.
- Skrypt działa we własnym katalogu i ma bezpośredni dostęp do terminala, w tym do `input()`.

## Instalacja jedną komendą

Skopiuj do terminala:

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/synakkk/PythonScriptLauncher/main/install.sh)
```

Nie używaj `sudo`. Komenda pobiera i wykonuje instalator z tego repozytorium. Instalator pobiera launcher, przygotowuje środowisko z biblioteką Rich i ustawia go jako domyślną aplikację dla plików Pythona bieżącego użytkownika.

Jeżeli zmienisz nazwę konta, repozytorium lub gałęzi, popraw powyższy URL i domyślne wartości `REPO` / `REF` w `install.sh`. Alternatywnie przekaż je instalatorowi:

```bash
PSL_REPO=twoje-konto/twoje-repo PSL_REF=main bash <(curl -fsSL https://raw.githubusercontent.com/twoje-konto/twoje-repo/main/install.sh)
```

### Wymagania

Linux z graficznym środowiskiem obsługującym pliki `.desktop`, zainstalowany emulator terminala, Bash, Python 3.9 lub nowszy z modułami `venv` i `pip`, `xdg-utils` oraz `curl` (dla powyższej komendy). Połączenie z internetem służy do pobrania launchera i, jeśli potrzeba, Rich.

Przykładowe przygotowanie systemu:

```bash
# Debian / Ubuntu / Linux Mint
sudo apt install python3 python3-venv python3-pip xdg-utils curl

# Arch Linux
sudo pacman -S --needed python python-pip xdg-utils curl

# Fedora
sudo dnf install python3 python3-pip xdg-utils curl
```

Instalator korzysta z `/usr/bin/python3`. Można wskazać inny interpreter przez `PSL_PYTHON=/pełna/ścieżka/python3`. Rich działa w osobnym środowisku launchera; zależności uruchamianych skryptów nadal muszą być dostępne w ich interpreterze. Instalator nie instaluje zależności poszczególnych skryptów.

### Instalacja z pobranego repozytorium

```bash
git clone https://github.com/synakkk/PythonScriptLauncher.git
cd PythonScriptLauncher
bash install.sh
```

Gdy `install.sh` znajduje się obok `run-python-terminal.py`, instalator używa lokalnego pliku launchera.

## Użycie

Kliknij dwukrotnie plik `.py` w menedżerze plików lub na pulpicie. Nie wymaga on ustawienia bitu wykonywalności ani dodawania shebanga.

Niektóre menedżery plików mają osobne ustawienie dla wykonywalnych plików tekstowych. Jeśli pojawi się pytanie, wybierz **Otwórz / Open** lub **Python Script Launcher**. W preferencjach menedżera ustaw otwieranie wykonywalnych plików tekstowych w przypisanej aplikacji, jeśli menedżer zamiast tego uruchamia je bezpośrednio. Obsługa ikon na pulpicie zależy od środowiska graficznego.

Można też wywołać launcher w już otwartym terminalu:

```bash
~/.local/bin/run-python-terminal /pełna/ścieżka/skrypt.py
```

Bez lokalnego `.venv` skrypt korzysta z interpretera wybranego podczas instalacji. Pliki `.py` są uruchamiane po dwukliku, więc otwieraj w ten sposób wyłącznie skrypty, którym ufasz.

## Pliki instalacji

| Ścieżka | Zawartość |
| --- | --- |
| `~/.local/bin/run-python-terminal` | Polecenie uruchamiające launcher |
| `~/.local/share/python-script-launcher/launcher.py` | Kod launchera |
| `~/.local/share/python-script-launcher/venv/` | Środowisko dla Rich |
| `~/.local/share/python-script-launcher/previous-defaults.tsv` | Poprzednie skojarzenia plików |
| `~/.local/share/applications/python-script-launcher.desktop` | Integracja z menedżerem plików |

Jeśli ustawiono `XDG_DATA_HOME`, instalator używa go zamiast `~/.local/share`. Poprzedni plik `~/.local/bin/run-python-terminal`, jeżeli istniał, zostaje zachowany jako `run-python-terminal.before-python-script-launcher`.

Ponowne wykonanie komendy instalacyjnej aktualizuje launcher. Pierwotna kopia zapasowa oraz zapis poprzednich skojarzeń zostają zachowane.

## Przywrócenie poprzedniej aplikacji

Właściwości dowolnego pliku `.py` → **Otwieranie za pomocą / Open With** → wybierz edytor lub inną aplikację i ustaw jako domyślną. Poprzednie identyfikatory aplikacji znajdziesz w `previous-defaults.tsv` i możesz przywrócić je poleceniem `xdg-mime default IDENTYFIKATOR.desktop text/x-python` (analogicznie dla pozostałych typów zapisanych w pliku).

Po zmianie skojarzeń możesz usunąć pliki instalacji wymienione powyżej. Jeżeli chcesz przywrócić dawny launcher, przenieś kopię `run-python-terminal.before-python-script-launcher` na `run-python-terminal`.

## Integracja z pulpitem

Instalacja używa [standardu Desktop Entry](https://specifications.freedesktop.org/desktop-entry/latest-single/) (`Terminal=true`, `Exec`, `MimeType`) oraz `xdg-mime`. Dzięki temu terminal dobiera środowisko graficzne, bez wpisanej na sztywno nazwy GNOME Terminal.
