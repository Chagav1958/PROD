// V2: сохранение пользовательских промптов (миграция save-prompts.js).
import fs from "node:fs"
import path from "node:path"

function appendToLog(archiveFile, tempFile, text, msgTime) {
  try {
    const d = msgTime ? new Date(msgTime) : new Date()
    const ts = d.toLocaleString("ru-RU", { timeZone: "Europe/Moscow" })
    const firstLine = String(text).split("\n")[0] || ""
    const shortName = firstLine.length > 60 ? firstLine.substring(0, 57) + "..." : firstLine
    const entry = `[${ts}]\nИмя: ${shortName}\n${text}\n${"=".repeat(60)}\n`
    fs.appendFileSync(archiveFile, entry, "utf-8")
    fs.appendFileSync(tempFile, `[${ts}]\n${text}\n${"=".repeat(60)}\n`, "utf-8")
  } catch (e) {}
}

export default {
  id: "ais.save-prompts",
  async setup(ctx) {
    const projectRoot = ctx.location.directory
    const archiveDir = path.join(projectRoot, "archives", "prompts")
    const archiveFile = path.join(archiveDir, "prompts_archive.log")
    const tempDir = path.join(projectRoot, "temp")
    const tempFile = path.join(tempDir, "user_prompts.log")
    try { fs.mkdirSync(archiveDir, { recursive: true }) } catch (e) {}
    try { fs.mkdirSync(tempDir, { recursive: true }) } catch (e) {}

    // V1 chat.message(role=user) -> V2 prompt hook
    await ctx.session.hook("prompt", (event) => {
      try {
        const text = (event.prompt && event.prompt.text) || ""
        if (text.trim().length >= 5) appendToLog(archiveFile, tempFile, text.trim(), null)
      } catch (e) {}
    })

    // V1 tool map -> V2 tool transform
    await ctx.tool.transform((editor) => {
      editor.add({
        name: "save_prompt",
        description: "Сохраняет промпт пользователя в архив.",
        input: {
          type: "object",
          properties: { text: { type: "string" }, timestamp: { type: "string" } },
          required: ["text"],
          additionalProperties: false,
        },
        async execute(input) {
          const text = (input && input.text) || ""
          if (text.trim().length >= 5) {
            appendToLog(archiveFile, tempFile, text.trim(), input.timestamp || null)
            return { content: "OK" }
          }
          return { content: "SKIP: too short" }
        },
      })
    })
  },
}
