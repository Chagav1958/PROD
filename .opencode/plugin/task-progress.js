// V2: прогресс задач при промпте (миграция task-progress.js).
import fs from "node:fs"
import path from "node:path"

export default {
  id: "ais.task-progress",
  async setup(ctx) {
    const tempDir = path.join(ctx.location.directory, "temp")
    const triggerFile = path.join(tempDir, "show_task_dialog.trigger")
    try { fs.mkdirSync(tempDir, { recursive: true }) } catch (e) {}

    // V1 chat.message(role=user) -> V2 prompt hook
    await ctx.session.hook("prompt", (event) => {
      try {
        const text = ((event.prompt && event.prompt.text) || "").trim()
        if (!text) return
        if (
          text.startsWith("/") ||
          text === "РР" || text === "СОХР" || text === "СОКР" || text === "ЦИКЛ" ||
          text.startsWith("FIX") || text.startsWith("EDIT") || text.startsWith("НОМ")
        ) return
        fs.writeFileSync(triggerFile, new Date().toISOString(), "utf-8")
      } catch (e) {}
    })
  },
}
