# gost-word-kit — Плагин Antigravity для курсовых, ВКР и Word по ГОСТ

Готовый плагин (bundle) для **Google Antigravity**: переносит 1-в-1 правила оформления по **ГОСТ 7.32-2017**, требования и шаблоны **ГУАП**, работу с `.docx` на уровне OOXML, конвертацию формул в нативные **Word OMML** и редактуру текста от ИИ-штампов.

---

## Установка одной фразой (для другого агента Antigravity)

Просто отправьте другому агенту Antigravity ссылку на этот репозиторий и напишите:

> «Установи плагин `gost-word-kit` из `https://github.com/nyxtral/gost-word-kit.git` по инструкции из `README.md` и настрой все зависимости, чтобы всё работало.»

### Инструкция для агента Antigravity (выполнять по шагам)

1. Клонируйте репозиторий во временную папку или сразу в каталог плагинов Antigravity:
   - **Windows:**
     ```powershell
     git clone https://github.com/nyxtral/gost-word-kit.git "$env:USERPROFILE\.gemini\config\plugins\gost-word-kit"
     powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\.gemini\config\plugins\gost-word-kit\install.ps1"
     ```
   - **macOS / Linux:**
     ```bash
     git clone https://github.com/nyxtral/gost-word-kit.git ~/.gemini/config/plugins/gost-word-kit
     bash ~/.gemini/config/plugins/gost-word-kit/install.sh
     ```
2. Проверьте итоговый вывод `Verification summary`:
   - Все компоненты плагина (`Plugin manifest`, `Rules`, `Skills`) должны быть `[OK]`.
   - Python-пакеты (`lxml`, `defusedxml`, `python-docx`) должны быть `[OK]`.
   - Если `Pandoc`, `LibreOffice (soffice)` или `Poppler (pdftoppm)` помечены `[MISSING]` и не установились автоматически, сообщите пользователю конкретную команду установки для его ОС.
3. Плагин подхватывается Antigravity автоматически со следующего хода (перезапуск нужен только если страница плагина в UI ещё не обновила кэш).

---

## Что внутри плагина

| Компонент | Путь | Назначение |
| :--- | :--- | :--- |
| **Манифест** | `plugin.json` | Метаданные плагина и стартовые промпты |
| **Постоянные правила** | `rules/AGENTS.md` | ГОСТ 7.32-2017 (поля, шрифт, заголовки, таблицы, рисунки, формулы, ссылки, чек-лист) |
| **Скилл `docx`** | `skills/docx/` | Создание `.docx` (`docx-js`), XML-правка, `merge_runs.py`, комментарии, XSD-валидация, рендер в PDF/JPG |
| **Скилл `word-formula-omml`** | `skills/word-formula-omml/` | Конвертация текстовых и LaTeX-формул внутри `.docx` в нативные редактируемые формулы Word (OMML) с аудитом и сохранением стилей |
| **Скилл `humanizer`** | `skills/humanizer/` | Редактура текста от ИИ-штампов без потери смысла и научного стиля |
| **Скилл `guap-vkr`** | `skills/guap-vkr/` | Официальные требования ГУАП и прямые ссылки на бланки, титульные листы, `.dotx`-шаблоны и ГОСТы |

---

## Зависимости

- **Python 3.11+** + `requirements.txt` (`lxml`, `defusedxml`, `python-docx`)
- **Node.js** + глобальный пакет `docx` (`npm install -g docx`) — для генерации новых `.docx`
- **Pandoc** — чтение `.docx` в Markdown и генерация эталонных OMML-формул
- **LibreOffice (`soffice`)** + **Poppler (`pdftoppm`)** — визуальная проверка страниц (`.docx → .pdf → .jpg`) и `accept_changes.py`

> Если системные утилиты уже стоят или не нужны, запустите установщик с флагом `-SkipSystemTools` (Windows) или `--skip-system-tools` (macOS/Linux).
