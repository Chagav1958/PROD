// V2: LoopGuard — обнаружение зацикливания (миграция loop-guard.js).
// V1 chat.message(assistant) -> V2 context hook (event.messages + event.system).
import fs from "node:fs"
import path from "node:path"

const filePathRegex = /[A-Za-z]:\\(?:[^\\\s]+\\)*[^\\\s:*?"<>|]+(?:\.[a-zA-Z0-9]+)?|\b(?:bin|scripts|config|docs|temp|tools|rules|archives)\\[^\s:]+/gi

function extractFilePaths(text) {
  const matches = String(text).match(filePathRegex) || []
  return [...new Set(matches.map((m) => m.toLowerCase().replace(/[\\/]+$/g, "")))]
}
function extractToolNames(text) {
  const tools = []
  if (/\b(?:edit|Edit)\b/.test(text)) tools.push("edit")
  if (/\bbash\b/.test(text)) tools.push("bash")
  if (/\bread\b/.test(text)) tools.push("read")
  if (/\bgrep\b/.test(text) || /\bglob\b/.test(text)) tools.push("search")
  if (/\bwrite\b/.test(text)) tools.push("write")
  return tools
}
function textOf(msg) {
  if (!msg) return ""
  if (typeof msg.content === "string") return msg.content
  const parts = msg.parts || msg.content
  if (Array.isArray(parts)) return parts.map((p) => (p && (p.text || p.content)) || "").join("\n")
  return ""
}
function detectLoop(history) {
  if (history.length < 6) return null
  const recent = history.slice(-8)
  const allFiles = recent.flatMap((a) => a.files)
  const fileCounts = {}
  allFiles.forEach((f) => { fileCounts[f] = (fileCounts[f] || 0) + 1 })
  const topFiles = Object.entries(fileCounts).filter(([, c]) => c >= 3).sort((a, b) => b[1] - a[1])
  if (topFiles.length > 0) {
    const [file, count] = topFiles[0]
    return { type: "file_edit_loop", detail: file, count, message: `Файл "${file}" изменён/упомянут ${count} раз(а) за ${recent.length} последних действий` }
  }
  const toolSeqs = recent.map((a) => a.tools.join(",")).filter((t) => t)
  if (toolSeqs.length >= 4) {
    let alt = 0
    for (let i = 1; i < toolSeqs.length; i++) {
      if ((toolSeqs[i - 1].includes("edit") && toolSeqs[i].includes("bash")) || (toolSeqs[i - 1].includes("bash") && toolSeqs[i].includes("edit"))) alt++
    }
    if (alt >= 3) return { type: "tool_alternation_loop", detail: "edit↔bash", count: alt, message: `Чередование edit↔bash обнаружено ${alt} раз(а)` }
  }
  const lastTools = recent.slice(-4).map((a) => a.tools.join(",")).filter((t) => t)
  if (lastTools.length === 4) {
    const unique = [...new Set(lastTools)]
    if (unique.length === 1 && unique[0] !== "") return { type: "single_tool_loop", detail: unique[0], count: 4, message: `Инструмент "${unique[0]}" вызван 4+ раз(а) подряд` }
  }
  return null
}

export default {
  id: "ais.loop-guard",
  async setup(ctx) {
    const tempDir = path.join(ctx.location.directory, "temp")
    const historyFile = path.join(tempDir, "loop_history.json")
    const triggerFile = path.join(tempDir, "loop_guard.trigger")
    const warningFile = path.join(tempDir, "loop_warning.json")
    try { fs.mkdirSync(tempDir, { recursive: true }) } catch (e) {}
    let actionHistory = []
    try { if (fs.existsSync(historyFile)) actionHistory = JSON.parse(fs.readFileSync(historyFile, "utf-8")) } catch (e) {}
    try { fs.unlinkSync(triggerFile) } catch (e) {}

    await ctx.session.hook("context", (event) => {
      try {
        const msgs = event.messages || []
        const last = [...msgs].reverse().find((m) => m && (m.role === "assistant" || m.type === "assistant"))
        const content = textOf(last).trim()
        if (!content) return
        actionHistory.push({ ts: Date.now(), len: content.length, files: extractFilePaths(content), tools: extractToolNames(content) })
        if (actionHistory.length > 25) actionHistory = actionHistory.slice(-25)
        try { fs.writeFileSync(historyFile, JSON.stringify(actionHistory.slice(-25)), "utf-8") } catch (e) {}
        if (actionHistory.length >= 6) {
          const loop = detectLoop(actionHistory)
          if (loop) {
            try {
              fs.writeFileSync(warningFile, JSON.stringify({ detected: new Date().toISOString(), ...loop }, null, 2), "utf-8")
              fs.writeFileSync(triggerFile, loop.message, "utf-8")
            } catch (e) {}
            if (Array.isArray(event.system)) {
              event.system.push({ type: "text", text: "⚠️ LoopGuard: Обнаружен цикл!\n" + loop.message + "\nПроанализируйте корневую причину и попробуйте ДРУГОЙ подход. Не повторяйте те же действия." })
            }
          }
        }
      } catch (e) {}
    })
  },
}
