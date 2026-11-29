"""
Интерактивный справочник для скретчпад-калькулятора IPython.
Выполняется после 00-calc.py:
  - hh()      -> компактная 2-колоночная сетка на 7 строк прямо в консоль
  - hh(имя)   -> подробная документация с примерами в пейджере (листать: j/k, выйти: q)
"""

import inspect
import textwrap

from IPython.core.page import page

# Цвета ANSI в палитре Gruvbox
_YELLOW = "\033[1;33m"
_AQUA = "\033[1;36m"
_GRAY = "\033[0;37m"
_DIM = "\033[2m"
_RESET = "\033[0m"

_SHORT_DESC = {
    "cp": "в буфер обмена",
    "paste": "из буфера обмена",
    "autocopy": "автокопир. вкл/выкл",
    "uid": "UUID4 строка",
    "pw": "токен / пароль",
    "now": "UTC ISO-8601",
    "ts": "Unix timestamp",
    "from_ts": "сек/мс -> дата",
    "j": "парсер JSON",
    "b64e": "в Base64",
    "b64d": "из Base64",
    "jwt": "payload JWT",
}


def hh(func=None) -> None:
    """Выводит компактную шпаргалку по всем командам или подробную справку в пейджере.

    Примеры:
      hh()       -> показать таблицу всех команд в 2 колонки прямо в консоль
      hh(jwt)    -> открыть подробную документацию и примеры для jwt в пейджере (выход: q)
    """
    if func is not None:
        sig = f"{func.__name__}{inspect.signature(func)}"
        doc = inspect.getdoc(func) or "Описание отсутствует."
        out = (
            f"\n{_YELLOW}{sig}{_RESET}\n"
            f"{_GRAY}{textwrap.indent(doc, '  ')}{_RESET}\n\n"
            f"{_DIM}(листать: j / k  |  закрыть справку: q){_RESET}\n"
        )
        page(out)
        return

    helpers = globals().get("CALC_HELPERS", [])
    rows = []
    for fn in helpers:
        sig = f"{fn.__name__}{inspect.signature(fn)}"
        short = _SHORT_DESC.get(fn.__name__, "")
        rows.append(f"{_AQUA}{sig:<16}{_RESET} {_GRAY}{short:<19}{_RESET}")

    half = (len(rows) + 1) // 2
    left_col = rows[:half]
    right_col = rows[half:]

    lines = [
        f"{_YELLOW}∑ Команды скретчпада{_RESET} {_DIM}(подробнее в пейджере: hh(имя) | выход из пейджера: q){_RESET}",
    ]
    for idx in range(half):
        left = left_col[idx]
        right = right_col[idx] if idx < len(right_col) else ""
        lines.append(f"  {left} {_DIM}│{_RESET} {right}")

    print("\n".join(lines))


# print(f"{_GRAY}🧮 IPython готов (автокопирование: ВКЛ | справка: {_YELLOW}hh(){_GRAY}){_RESET}")

# print(
#     f"{_GRAY} \u000f0a9a  IPython готов (автокопирование: ВКЛ | справка: {_YELLOW}hh(){_GRAY}){_RESET}"
# )

print(f"{_GRAY}∑ IPython готов (автокопирование: ВКЛ | справка: {_YELLOW}hh(){_GRAY}){_RESET}")
