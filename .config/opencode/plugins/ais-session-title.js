// AIS V2 plugin: единое именование сессий.
// Приоритет: если промпт начинается с "TASK <ключ>" -> "<КЛЮЧ> YYYY-MM-DD HH:MM";
// иначе -> "<папка проекта> YYYY-MM-DD HH:MM:SS".
// Объединяет бывшие ais-session-title.js и task-session-rename.js.
import fs from "node:fs"
import os from "node:os"
import path from "node:path"

const debugFile = path.join(os.homedir(), ".config", "opencode", "session-title-debug.log")
function log(msg) {
  try { fs.appendFileSync(debugFile, `[${new Date().toISOString()}] ${msg}\n`, "utf8") } catch (e) {}
}

const TASK_RE = /^TASK\s+(SUPRT-\d+|SYBASE-\d+|BSI-\d+|[A-Z]{2,}-\d+)/i

const pad = (n) => String(n).padStart(2, "0")
function stamp(withSeconds) {
  const d = new Date()
  const base =
    d.getFullYear() + "-" + pad(d.getMonth() + 1) + "-" + pad(d.getDate()) +
    " " + pad(d.getHours()) + ":" + pad(d.getMinutes())
  return withSeconds ? base + ":" + pad(d.getSeconds()) : base
}
function projectName(dir) {
  const base = String(dir || "").replace(/[\\/]+$/, "").split(/[\\/]/).filter(Boolean).pop()
  return base || "opencode"
}
function dirOf(event, ctx) {
  const d = (event && event.data) || {}
  return (
    (d.location && d.location.directory) ||
    (event && event.location && event.location.directory) ||
    (ctx && ctx.location && ctx.location.directory) ||
    ""
  )
}
function sessionIDOf(event) {
  return (
    (event && event.sessionID) ||
    (event && event.session && (event.session.id || event.session.sessionID)) ||
    (event && event.sessionId) ||
    (event && event.data && event.data.sessionID) ||
    ""
  )
}
function taskKeyFromMessages(event) {
  const msgs = (event && event.messages) || []
  for (const m of msgs) {
    const t = typeof m?.content === "string"
      ? m.content
      : Array.isArray(m?.parts) ? m.parts.map((p) => (p && p.text) || "").join("\n") : ""
    const mm = TASK_RE.exec(String(t).trim())
    if (mm) return mm[1].toUpperCase()
  }
  return ""
}

export default {
  id: "ais-session-title",
  setup(ctx) {
    const controller = new AbortController()
    const taskKeys = new Map() // sessionID -> KEY

    // 1) создание сессии -> "<папка> YYYY-MM-DD HH:MM:SS"
    void (async () => {
      try {
        for await (const event of ctx.event.subscribe({ signal: controller.signal })) {
          try {
            if (!event || event.type !== "session.created") continue
            const d = event.data || {}
            if (d.parentID) continue
            const sid = d.sessionID || d.id
            if (!sid) continue
            const title = projectName(dirOf(event, ctx)) + " " + stamp(true)
            await ctx.session.update({ sessionID: sid, title })
            log("session.created " + sid + " -> " + title)
          } catch (e) { log("ERR " + (e && e.message)) }
        }
      } catch (e) { log("subscribe ERR " + (e && e.message)) }
    })()

    // 2) промпт "TASK <ключ>" -> "<КЛЮЧ> YYYY-MM-DD HH:MM"
    void (async () => {
      try {
        await ctx.session.hook("prompt", async (event) => {
          try {
            const text = ((event.prompt && event.prompt.text) || "").trim()
            const m = TASK_RE.exec(text)
            if (!m) return
            const key = m[1].toUpperCase()
            const sid = sessionIDOf(event)
            if (sid) taskKeys.set(sid, key)
            if (!sid) return
            const title = key + " " + stamp(false)
            await ctx.session.update({ sessionID: sid, title })
            log("prompt TASK " + sid + " -> " + title)
          } catch (e) { log("prompt ERR " + (e && e.message)) }
        })
      } catch (e) { log("prompt hook ERR " + (e && e.message)) }
    })()

    // 3) не дать авто-генерации переименовать: TASK-ключ, если был, иначе папка
    void (async () => {
      try {
        await ctx.session.hook("title", (event) => {
          try {
            const sid = sessionIDOf(event)
            let key = sid ? taskKeys.get(sid) : ""
            if (!key) key = taskKeyFromMessages(event)
            if (key && sid) taskKeys.set(sid, key)
            const title = key
              ? key + " " + stamp(false)
              : projectName(dirOf(event, ctx)) + " " + stamp(false)
            event.result = { ...(event.result || {}), title }
          } catch (e) { log("title hook ERR " + (e && e.message)) }
        })
        log("title hook registered")
      } catch (e) { log("title hook register ERR " + (e && e.message)) }
    })()

    return () => controller.abort()
  },
}
