// V2: интеграция Claude Code как инструментов (миграция claude-code.js).
import { execSync } from "node:child_process"

function buildPBPrompt(task, file, context) {
  const prompts = {
    analyse: `Проанализируй объект PowerBuilder в файле ${file}. Опиши: 1) Назначение объекта 2) Ключевые функции/события 3) Зависимости 4) Потенциальные проблемы. ${context || ""}`,
    refactor: `Выполни рефакторинг объекта PowerBuilder в файле ${file}. ${context || "Улучши читаемость, убери дублирование, оптимизируй SQL-запросы внутри PowerScript."}`,
    compare: `Сравни объект PowerBuilder ${file} с эталонной версией. Найди отличия и опиши их влияние. ${context || ""}`,
    generate: `Сгенерируй код PowerBuilder для ${file} на основе требований: ${context || ""}`,
  }
  return prompts[task] || `Обработай файл PowerBuilder ${file}. ${context || ""}`
}
function buildSQLPrompt(task, file, context) {
  const prompts = {
    analyse: `Проанализируй SQL-процедуру (Sybase ASE 15.5) в файле ${file}. Опиши: 1) Что делает процедура 2) Используемые таблицы 3) План выполнения 4) Возможные оптимизации. ${context || ""}`,
    fix: `Исправь ошибки в SQL-процедуре Sybase ASE 15.5 в файле ${file}. ${context || "Проверь синтаксис, корректность JOIN, обработку NULL."}`,
    explain: `Объясни логику работы SQL-процедуры Sybase ASE в файле ${file}. ${context || "Опиши пошагово алгоритм."}`,
    review: `Выполни code review SQL-процедуры Sybase ASE 15.5 в файле ${file}. ${context || "Проверь: именование, транзакции, блокировки, производительность."}`,
  }
  return prompts[task] || `Обработай SQL-файл Sybase ASE ${file}. ${context || ""}`
}

export default {
  id: "ais.claude-code",
  async setup(ctx) {
    await ctx.tool.transform((editor) => {
      editor.add({
        name: "claude_pb",
        description: "Вызвать Claude Code для анализа/рефакторинга объекта PowerBuilder (.sr*)",
        input: {
          type: "object",
          properties: {
            task: { type: "string", description: "analyse | refactor | compare | generate" },
            file: { type: "string", description: "Путь к файлу .sr*" },
            context: { type: "string" },
          },
          required: ["task", "file"],
          additionalProperties: false,
        },
        async execute(input) {
          const prompt = buildPBPrompt(input.task, input.file, input.context)
          try {
            return { content: execSync(`claude -p "${prompt.replace(/"/g, '\\"')}" --model sonnet --output-format text --add-dir "C:\\AIS\\AI\\Prod"`, { timeout: 120000, encoding: "utf8", maxBuffer: 10 * 1024 * 1024 }) }
          } catch (e) {
            return { content: `Ошибка Claude Code: ${e.stderr || e.message}` }
          }
        },
      })
      editor.add({
        name: "claude_sql",
        description: "Вызвать Claude Code для анализа SQL (Sybase ASE хранимые процедуры)",
        input: {
          type: "object",
          properties: {
            task: { type: "string", description: "analyse | fix | explain | review" },
            file: { type: "string", description: "Путь к .sql файлу" },
            context: { type: "string" },
          },
          required: ["task", "file"],
          additionalProperties: false,
        },
        async execute(input) {
          const prompt = buildSQLPrompt(input.task, input.file, input.context)
          try {
            return { content: execSync(`claude -p "${prompt.replace(/"/g, '\\"')}" --model sonnet --output-format text`, { timeout: 120000, encoding: "utf8", maxBuffer: 10 * 1024 * 1024 }) }
          } catch (e) {
            return { content: `Ошибка Claude Code: ${e.stderr || e.message}` }
          }
        },
      })
    })
  },
}
