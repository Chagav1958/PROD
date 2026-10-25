// V2: энфорсер PB/SQL (миграция pb-sql-enforcer.js с V1 на V2).
// V1: export default async (ctx, options) => ({ "tool.execute.before": fn, "tool.execute.after": fn2, tool: {...} })
// V2: export default { id, setup(ctx) } с ctx.tool.hook(...) и ctx.tool.transform(...).
import fs from "node:fs"
import path from "node:path"
import { execSync, spawn } from "node:child_process"

const LSP_PROXY = "C:\\AIS\\AI\\PB_LSP\\bin\\LspProxy.exe"

const PB_EXTS = [".srw", ".sru", ".srd", ".sra", ".srs", ".srm", ".srf"]
const SQL_EXTS = [".sql"]
const TARGET_EXTS = PB_EXTS.concat(SQL_EXTS)
const EDIT_TOOLS = ["edit", "write", "apply_patch"]
const VALIDATION_TTL_MS = 10 * 60 * 1000

const CREDITS_BY_TOOL = {
  "sybase-docs_validate_code": 2,
  claude_pb: 1,
  claude_sql: 1,
  "rules-mcp_get_rule": 1,
  "rules-mcp_preflight_check": 1,
  "sybase-docs_search_docs": 1,
}

const FORBIDDEN = [
  { re: /iif\s*\(/gi, desc: "iif(...) нет в PowerScript — используйте if/then/else" },
  { re: /\?\?/g, desc: "?? (склейка null) — это C#/JS, не PB/SQL" },
  { re: /\?\./g, desc: "?. (optional chaining) — это JS/C#, не PB/SQL" },
  { re: /=>/g, desc: "=> (стрелка-лямбда) — не используется в PowerScript/SQL" },
  { re: /\bSwitch\s*\(/gi, desc: "Switch(...) есть только в PowerScript 12+, проверьте по документации" },
]

const ALLOWED_ICONS = ["Information!", "StopSign!", "Exclamation!", "Question!", "None!", "Error!", "Asterisk!", "Hand!"]
const KNOWN_BAD_ICONS = ["Warning!", "Warn!", "WarningExclamation!", "Critical!", "Fatal!"]

// --- чистые хелперы (без projectRoot) ---
function isLspRunning() {
  try {
    const out = execSync('tasklist /FI "IMAGENAME eq LspProxy.exe" /NH', { encoding: "utf-8", stdio: ["ignore", "pipe", "ignore"] })
    return !!(out && out.toLowerCase().indexOf("lspproxy.exe") !== -1)
  } catch (e) { return false }
}
function ensureLspStarted() {
  if (isLspRunning()) return { started: false, reason: "already running" }
  try {
    const proc = spawn(LSP_PROXY, ["--pipe"], { detached: true, stdio: "ignore", windowsHide: true })
    proc.unref()
    return { started: true, pid: proc.pid }
  } catch (e) { return { started: false, reason: String((e && e.message) || e) } }
}
function scanBadIcons(text) {
  if (typeof text !== "string" || text.trim() === "") return []
  const issues = []
  for (const bad of KNOWN_BAD_ICONS) {
    if (text.indexOf(bad) !== -1) {
      issues.push(bad + " — выдуманная константа messageBox, в проекте НЕ используется. Разрешены: " + ALLOWED_ICONS.join(", "))
    }
  }
  return issues
}
function isTarget(filePath) {
  if (typeof filePath !== "string" || filePath.trim() === "") return false
  return TARGET_EXTS.indexOf(path.extname(filePath).toLowerCase()) !== -1
}
function extractNewCode(toolName, args) {
  if (!args) return ""
  if (toolName === "write") return String(args.content || args.text || "")
  if (toolName === "edit") return String(args.newString || args.replaceAll || "")
  const patch = String(args.patchText || args.patch || "")
  const added = []
  for (const line of patch.split(/\r?\n/)) {
    if (line.length > 1 && line[0] === "+" && line[1] !== "+" && line[1] !== "-") added.push(line.slice(1))
  }
  return added.join("\n")
}
function scanCode(text) {
  if (typeof text !== "string" || text.trim() === "") return []
  const issues = []
  for (const item of FORBIDDEN) if (item.re.test(text)) issues.push(item.desc)
  return issues
}

export default {
  id: "ais.pb-sql-enforcer",
  async setup(ctx) {
    const projectRoot = ctx.location.directory
    const stateDir = path.join(projectRoot, ".opencode", "session")
    const stateFile = path.join(stateDir, "pb-sql-enforcer.json")
    const serviceCfgFile = path.join(projectRoot, "config", "pb_service.json")
    const mode = (ctx.options && ctx.options.mode === "warn") ? "warn" : "block"

    const loadState = () => {
      try {
        if (fs.existsSync(stateFile)) {
          const parsed = JSON.parse(fs.readFileSync(stateFile, "utf-8"))
          if (parsed && typeof parsed.credits === "number") return parsed
        }
      } catch (e) {}
      return { credits: 0, lastValidation: 0, history: [] }
    }
    const saveState = (state) => {
      try {
        if (!fs.existsSync(stateDir)) fs.mkdirSync(stateDir, { recursive: true })
        fs.writeFileSync(stateFile, JSON.stringify(state, null, 2), "utf-8")
      } catch (e) {}
    }
    const state = loadState()

    const loadServiceConfig = () => {
      try {
        if (fs.existsSync(serviceCfgFile)) return JSON.parse(fs.readFileSync(serviceCfgFile, "utf-8"))
      } catch (e) {}
      return null
    }
    const measureEnabled = (cfg, key) => (!cfg || !cfg.measures || !cfg.measures[key]) ? true : cfg.measures[key].enabled !== false
    const bumpServiceStat = (cfg, key) => {
      try {
        if (!cfg || !cfg.stats) return
        if (typeof cfg.stats[key] === "number") cfg.stats[key] += 1
        fs.writeFileSync(serviceCfgFile, JSON.stringify(cfg, null, 2), "utf-8")
      } catch (e) {}
    }
    const addCredits = (s, toolName) => {
      const gain = CREDITS_BY_TOOL[toolName] || 0
      if (gain <= 0) return
      s.credits += gain
      s.lastValidation = Date.now()
      s.history.push({ t: Date.now(), tool: toolName, gain })
      if (s.history.length > 50) s.history = s.history.slice(-50)
      saveState(s)
    }
    const expireCredits = (s) => {
      if (s.credits <= 0 || s.lastValidation <= 0) return false
      if (Date.now() - s.lastValidation <= VALIDATION_TTL_MS) return false
      s.credits = 0
      saveState(s)
      return true
    }
    const appendContexts = (ev, contexts) => {
      if (!contexts || contexts.length === 0) return
      const text = contexts.join("\n")
      try {
        if (typeof ev.output === "string") ev.output = ev.output ? ev.output + "\n\n" + text : text
        else if (typeof ev.result === "string") ev.result = ev.result ? ev.result + "\n\n" + text : text
        else if (ev.output && typeof ev.output === "object" && typeof ev.output.text === "string") ev.output.text = ev.output.text + "\n\n" + text
        else ev.output = text
      } catch (e) {}
    }

    let lspInfo = { checked: false, running: false, started: false, lastCheck: 0 }
    const lspStatus = () => {
      const TTL = 30000
      const now = Date.now()
      if (lspInfo.checked && (now - lspInfo.lastCheck) < TTL) return lspInfo
      lspInfo.running = isLspRunning()
      if (!lspInfo.running) {
        const r = ensureLspStarted()
        lspInfo.started = r.started
        if (r.started) lspInfo.running = true
      }
      lspInfo.checked = true
      lspInfo.lastCheck = now
      return lspInfo
    }

    // V1 "tool.execute.before" -> V2 ctx.tool.hook("execute.before")
    await ctx.tool.hook("execute.before", (event) => {
      const toolName = event.tool
      expireCredits(state)
      if (EDIT_TOOLS.indexOf(toolName) === -1) return
      const args = event.input || event.args || {}
      const filePath = String(args.filePath || args.file_path || "")
      if (!isTarget(filePath)) return

      const serviceCfg = loadServiceConfig()
      const m1enabled = measureEnabled(serviceCfg, "m1_enforcer_allowlist")
      const ext = path.extname(filePath).toLowerCase()

      if (state.credits <= 0) {
        if (!m1enabled) return
        const msg =
          "PBSQL-ENFORCER BLOCK: правка " + ext + "-файла запрещена без предварительной валидации. " +
          "Требование preflight.mdc п.0: ПЕРЕД правкой объекта PowerBuilder/ASA SQL необходимо вызвать " +
          "sybase-docs_validate_code (product \"pb12.5\" или \"ase15.5\") с фрагментом кода " +
          "и/или rules-mcp_get_rule(\"pb\"|\"sql\"). После валидации повторите правку. " +
          "(СЕРВИС PB M1: отключить меру — PBSERV -Off m1)"
        bumpServiceStat(serviceCfg, "m1_enforcer_blocks")
        throw new Error(msg)
      }

      const newCode = extractNewCode(toolName, args)
      if (m1enabled) {
        const iconIssues = scanBadIcons(newCode)
        if (iconIssues.length > 0) {
          bumpServiceStat(serviceCfg, "m1_enforcer_blocks")
          throw new Error(
            "PBSQL-ENFORCER BLOCK: в новом коде найдены выдуманные константы messageBox: " +
            iconIssues.join("; ") + ". Перепишите код, затем повторите правку. " +
            "(СЕРВИС PB M1: отключить меру — PBSERV -Off m1)"
          )
        }
      }
      const issues = scanCode(newCode)
      if (issues.length > 0) {
        if (!m1enabled) return
        bumpServiceStat(serviceCfg, "m1_enforcer_blocks")
        throw new Error(
          "PBSQL-ENFORCER BLOCK: в новом коде найдены подозрительные/запрещённые идиомы: " +
          issues.join("; ") + ". Перепишите код по документации sybase-docs, затем повторите правку."
        )
      }
    })

    // V1 "tool.execute.after" -> V2 ctx.tool.hook("execute.after")
    await ctx.tool.hook("execute.after", (event) => {
      const toolName = event.tool
      const contexts = []
      if (CREDITS_BY_TOOL[toolName]) {
        addCredits(state, toolName)
        contexts.push("PBSQL-ENFORCER INFO: валидация \"" + toolName + "\" получена, осталось кредитов: " + state.credits + ".")
      } else if (EDIT_TOOLS.indexOf(toolName) !== -1) {
        const args = event.input || event.args || {}
        const filePath = String(args.filePath || args.file_path || "")
        if (isTarget(filePath)) {
          let hint = null
          if (state.credits <= 0) {
            hint = "PBSQL-ENFORCER WARNING: правка выполнена БЕЗ предварительной валидации (кредитов не было). Следующая правка будет заблокирована, пока вы не вызовете sybase-docs_validate_code."
          } else {
            state.credits -= 1
            saveState(state)
            hint = "PBSQL-ENFORCER INFO: правка засчитана, списано 1 кредит валидации (осталось: " + state.credits + ")."
          }
          if (hint) contexts.push(hint)
        }
      }
      appendContexts(event, contexts)
    })

    // V1 tool map -> V2 ctx.tool.transform
    await ctx.tool.transform((editor) => {
      editor.add({
        name: "pb_enforce_status",
        description:
          "Показывает статус плагина-энфорсера PB/SQL: режим (block/warn), остаток кредитов валидации, " +
          "время последней валидации, историю кредитов, состояние LSP pb_lsp.",
        input: { type: "object", properties: {}, additionalProperties: false },
        async execute() {
          expireCredits(state)
          const isRecent = state.lastValidation > 0 ? new Date(state.lastValidation).toLocaleString("ru-RU") : "нет"
          const lastFive = state.history.slice(-5)
            .map((h) => "[" + new Date(h.t).toLocaleString("ru-RU") + "] " + h.tool + " +" + h.gain)
            .join("\n  ")
          const serviceCfg = loadServiceConfig()
          const m1 = measureEnabled(serviceCfg, "m1_enforcer_allowlist")
          const m4 = measureEnabled(serviceCfg, "m4_mandatory_claude")
          const m5 = measureEnabled(serviceCfg, "m5_wait_mcp")
          const lsp = lspStatus()
          const lspLine = lsp.running ? "ВКЛ" + (lsp.started ? " (запущен плагином)" : " (был запущен ранее)") : "ВЫКЛ (не удалось запустить LspProxy.exe)"
          return {
            content:
              "PBSQL-ENFORCER статус:\n" +
              "  режим: " + mode + "\n" +
              "  кредиты: " + state.credits + "\n" +
              "  TTL кредитов: " + (VALIDATION_TTL_MS / 60000) + " мин\n" +
              "  последняя валидация: " + isRecent + "\n" +
              "  файл состояния: " + stateFile + "\n" +
              "  LSP pb_lsp: " + lspLine + "\n" +
              "  СЕРВИС PB (config/pb_service.json):\n" +
              "    M1 enforcer+константы: " + (m1 ? "ВКЛ" : "ВЫКЛ") + "\n" +
              "    M4 валидация claude_*:  " + (m4 ? "ВКЛ" : "ВЫКЛ") + "\n" +
              "    M5 ждать MCP:          " + (m5 ? "ВКЛ" : "ВЫКЛ") + "\n" +
              "  история (до 5):\n  " + (lastFive || "(пусто)"),
          }
        },
      })
    })
  },
}
