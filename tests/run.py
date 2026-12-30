"""Uruchamia tests/test.lua w Lua 5.1, kazdy blok "do ... end" w osobnym procesie, kilka naraz.

    pip install lupa
    python tests/run.py          wszystkie bloki rownolegle
    lua5.1 tests/test.lua        to samo po kolei, bez Pythona
"""
from concurrent.futures import ProcessPoolExecutor
import locale
import os
from pathlib import Path
import sys
import time

ROOT = Path(__file__).resolve().parent.parent
LINES = (ROOT / "tests" / "test.lua").read_text(encoding="latin-1").split("\n")


def blocks():
    """Zakresy blokow z poziomu pliku; reszta pliku to wspolny poczatek, potrzebny kazdemu."""
    out, start = [], None
    for i, line in enumerate(LINES):
        if start is None and line.rstrip() == "do": start = i
        elif start is not None and line.rstrip() == "end":
            out.append((start, i))
            start = None
    assert start is None and out
    return out


def run(n):
    import lupa.lua51 as lua
    os.chdir(ROOT)
    locale.setlocale(locale.LC_ALL, "C")
    skip = {i for k, (a, b) in enumerate(blocks()) if k != n for i in range(a, b + 1)}
    code = "\n".join("" if i in skip else line for i, line in enumerate(LINES))      # puste wiersze trzymaja numeracje
    began, vm = time.time(), lua.LuaRuntime(encoding="latin-1")
    vm.execute("print = function() end")
    try: vm.execute(code)
    except lua.LuaError as e: return n, time.time() - began, str(e).split("\n")[0]
    return n, time.time() - began, None


if __name__ == "__main__":
    parts = blocks()
    began = time.time()
    with ProcessPoolExecutor(max(1, (os.cpu_count() or 2) - 4)) as pool: done = list(pool.map(run, range(len(parts))))
    bad = [(n, e) for n, _, e in done if e]
    for n, e in bad: print(f"BLAD w bloku {n + 1} (wiersz {parts[n][0] + 1}): {e}")
    slow = sorted(done, key=lambda v: -v[1])[:3]
    print(f"{'BLEDY: ' + str(len(bad)) if bad else 'OK'}, bloki: {len(parts)}, {time.time() - began:.0f} s; najdluzsze: " + ", ".join(f"{parts[n][0] + 1} ({t:.0f} s)" for n, t, _ in slow))
    sys.exit(bool(bad))
