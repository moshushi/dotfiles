"""
Работа с системным буфером обмена (Wayland wl-copy/wl-paste + фоллбек OSC 52)
и автоматическое копирование результатов вычислений в режиме калькулятора.
"""

import base64
import json
import shutil
import subprocess
import sys

from IPython.core.getipython import get_ipython

AUTO_COPY = True
_HAS_WL_COPY = shutil.which("wl-copy") is not None
_HAS_WL_PASTE = shutil.which("wl-paste") is not None


def _to_clipboard(val) -> int:
    """Сериализует значение (dict/list -> JSON, остальное -> str) и отправляет в буфер."""
    text = json.dumps(val, indent=2, ensure_ascii=False) if isinstance(val, (dict, list)) else str(val)
    if _HAS_WL_COPY:
        subprocess.Popen(
            ["wl-copy"],
            stdin=subprocess.PIPE,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
            start_new_session=True,
        ).communicate(input=text.encode("utf-8"))
    else:
        b64 = base64.b64encode(text.encode("utf-8")).decode("ascii")
        sys.stdout.write(f"\033]52;c;{b64}\a")
        sys.stdout.flush()
    return len(text)


def cp(val=None) -> None:
    """Копирует переданное значение (или последний результат Out[N]) в буфер обмена.

    Примеры:
      cp()             -> скопировать последний вычисленный результат
      cp({"ok": 1})    -> скопировать словарь как отформатированный JSON
    """
    if val is None:
        ip = get_ipython()
        res = ip.last_execution_result if ip else None
        val = res.result if res is not None else ""
    n = _to_clipboard(val)
    print(f"✓ В буфере ({n} симв.)")


def paste() -> str:
    """Возвращает текстовое содержимое системного буфера обмена Wayland.

    Пример:
      raw = paste()
    """
    if not _HAS_WL_PASTE:
        raise RuntimeError("Утилита wl-paste недоступна в этом окружении")
    return subprocess.run(["wl-paste", "-n"], capture_output=True, text=True).stdout


def autocopy() -> None:
    """Переключает режим автоматического копирования результатов (ВКЛ / ВЫКЛ).

    Пример:
      autocopy()
    """
    global AUTO_COPY
    AUTO_COPY = not AUTO_COPY
    print(f"⇄ Автокопирование результатов: {'ВКЛ' if AUTO_COPY else 'ВЫКЛ'}")


def _auto_copy_hook(result) -> None:
    """Хук post_run_cell: отправляет числа, строки, словари и списки в буфер."""
    if not AUTO_COPY or result.error_in_exec is not None or result.result is None:
        return
    val = result.result
    if isinstance(val, bool):
        return
    if isinstance(val, (int, float, str, dict, list, tuple)):
        _to_clipboard(val)


_ip = get_ipython()
if _ip is not None:
    existing = [cb.__name__ for cb in _ip.events.callbacks.get("post_run_cell", [])]
    if "_auto_copy_hook" not in existing:
        _ip.events.register("post_run_cell", _auto_copy_hook)

globals().setdefault("CALC_HELPERS", []).extend([cp, paste, autocopy])
