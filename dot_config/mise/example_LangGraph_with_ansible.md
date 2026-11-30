import subprocess
from typing import TypedDict, Literal
from pydantic import BaseModel, Field
from langchain_ollama import ChatOllama
from langgraph.graph import StateGraph, END

# =====================================================================
# 1. ОПРЕДЕЛЯЕМ ПАПКУ С ДОКУМЕНТАМИ (State)
# Этот словарь будет передаваться между всеми узлами нашего графа.
# =====================================================================
class AnsibleFixState(TypedDict):
    playbook_code: str      # Текущий текст YAML-плейбука
    lint_errors: str        # Текст ошибок, которые нашел ansible-lint
    iterations: int         # Счетчик попыток исправления (защита от вечного цикла)
    status: str             # Итоговый статус: "success" или "failed_max_retries"


# =====================================================================
# 2. НАСТРАИВАЕМ СТРОГИЙ ОТВЕТ ОТ НЕЙРОСЕТИ (Pydantic)
# Заставляем локальную LLM вернуть не болтовню, а строгое поле с кодом.
# =====================================================================
class FixedPlaybookSchema(BaseModel):
    explanation: str = Field(
        description="Краткое объяснение на русском, какие правила были исправлены"
    )
    fixed_yaml: str = Field(
        description="Полный исправленный валидный YAML код плейбука без markdown-оберток ```yaml"
    )


# Подключаемся к локальной модели Qwen3-Coder через Ollama
llm = ChatOllama(model="qwen3-coder:30b", temperature=0.1, num_ctx=16384)
# Оборачиваем модель в строгую схему вывода
structured_llm = llm.with_structured_output(FixedPlaybookSchema)


# =====================================================================
# 3. СОЗДАЕМ РАБОЧИЕ СТОЛЫ (Узлы / Nodes)
# Каждый узел принимает текущий State и возвращает словарь с обновленными ключами.
# =====================================================================

def run_linter_node(state: AnsibleFixState) -> dict:
    """
    Узел 1 (Детерминированный, 0 токенов):
    Сохраняет текущий код во временный файл и прогоняет через ansible-lint.
    """
    print(f"\n--- [Проверка линтером | Попытка #{state['iterations']}] ---")
    temp_file = "/tmp/test_playbook.yml"
    
    with open(temp_file, "w", encoding="utf-8") as f:
        f.write(state["playbook_code"])

    # Запускаем ansible-lint в компактном режиме (-p / --parseable)
    result = subprocess.run(
        ["ansible-lint", "-p", temp_file],
        capture_output=True,
        text=True
    )

    if result.returncode == 0:
        print("✅ Ошибок не найдено! Плейбук соответствует стандарту.")
        return {"lint_errors": "", "status": "success"}
    else:
        errors = result.stdout.strip() or result.stderr.strip()
        print(f"❌ Найдены нарушения:\n{errors}")
        return {"lint_errors": errors, "status": "has_errors"}


def fix_with_ai_node(state: AnsibleFixState) -> dict:
    """
    Узел 2 (AI-агент):
    Передает нейросети код и конкретные ошибки линтера, получает исправленный YAML.
    """
    print("🤖 Передаю ошибки в Qwen3-Coder для рефакторинга...")
    
    prompt = f"""Ты Senior DevOps и SDET инженер. Исправь Ansible плейбук строго по ошибкам линтера.
Обязательные требования:
- Используй полные имена модулей FQCN (например, ansible.builtin.copy).
- Не используй state: latest.
- Добавляй mode к файлам и set -euo pipefail в shell.

Текущий код плейбука:
{state['playbook_code']}

Ошибки ansible-lint, которые нужно устранить:
{state['lint_errors']}
"""
    # Вызываем модель и получаем гарантированно распарсенный объект Pydantic
    response: FixedPlaybookSchema = structured_llm.invoke(prompt)
    print(f"💡 Комментарий ИИ: {response.explanation}")

    # Возвращаем обновленный код и увеличиваем счетчик попыток на 1
    return {
        "playbook_code": response.fixed_yaml,
        "iterations": state["iterations"] + 1
    }


# =====================================================================
# 4. СОЗДАЕМ ИНСПЕКТОРА ОТК (Условная развилка / Conditional Edge)
# Эта функция решает, куда двигаться дальше по графу.
# =====================================================================
def route_after_lint(state: AnsibleFixState) -> Literal["fix_with_ai", "__end__"]:
    # Если ошибок нет — завершаем работу
    if state["status"] == "success":
        return "__end__"
    
    # Защита от бесконечного цикла: если сделали уже 3 попытки, останавливаемся
    if state["iterations"] >= 3:
        print("🛑 Превышен лимит попыток (3). Требуется вмешательство человека.")
        return "__end__"
    
    # Иначе отправляем на доработку нейросети
    return "fix_with_ai"


# =====================================================================
# 5. СОБИРАЕМ КОНВЕЙЕР (Граф)
# =====================================================================
workflow = StateGraph(AnsibleFixState)

# Добавляем узлы на схему
workflow.add_node("run_linter", run_linter_node)
workflow.add_node("fix_with_ai", fix_with_ai_node)

# Указываем, с какого узла начинается работа
workflow.set_entry_point("run_linter")

# После узла fix_with_ai ВСЕГДА возвращаемся на проверку в run_linter
workflow.add_edge("fix_with_ai", "run_linter")

# После run_linter решение принимает наш инспектор route_after_lint
workflow.add_conditional_edges(
    "run_linter",
    route_after_lint,
    {
        "fix_with_ai": "fix_with_ai",
        "__end__": END
    }
)

# Компилируем граф в готовую к запуску программу
app = workflow.compile()


# =====================================================================
# 6. ТЕСТОВЫЙ ЗАПУСК НА «ПЛОХОМ» ПЛЕЙБУКЕ
# =====================================================================
if __name__ == "__main__":
    bad_playbook = """---
- hosts: all
  tasks:
    - name: install nginx
      apt:
        name: nginx
        state: latest
    - copy:
        src: nginx.conf
        dest: /etc/nginx/nginx.conf
"""

    initial_state: AnsibleFixState = {
        "playbook_code": bad_playbook,
        "lint_errors": "",
        "iterations": 0,
        "status": ""
    }

    # Запускаем конвейер!
    final_state = app.invoke(initial_state)

    print("\n================ ИТОГОВЫЙ РЕЗУЛЬТАТ ================")
    print(final_state["playbook_code"])
