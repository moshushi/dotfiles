"""
Конфигурация оболочки IPython 9.x.
Управляется через chezmoi: dot_ipython/profile_default/ipython_config.py
Логика скретчпад-калькулятора вынесена в startup/00-calc.py, справка — в startup/99-help.py.
"""

c = get_config()  # noqa: F821

# Чистый старт без длинного баннера и автозакрытие скобок/кавычек
c.TerminalIPythonApp.display_banner = False
c.TerminalInteractiveShell.auto_match = True

# Vi-режим с визуальной сменой курсора и быстрым Esc
c.TerminalInteractiveShell.editing_mode = "vi"
c.TerminalInteractiveShell.modal_cursor = True
c.TerminalInteractiveShell.emacs_bindings_in_vi_insert_mode = True
c.TerminalInteractiveShell.timeoutlen = 0.05

# Встроенная тема gruvbox-dark в IPython 9.7+ (через colors + true_color)
c.TerminalInteractiveShell.true_color = True
c.TerminalInteractiveShell.colors = "gruvbox-dark"

# Выход по Ctrl+d без лишнего подтверждения
c.TerminalInteractiveShell.confirm_exit = False
