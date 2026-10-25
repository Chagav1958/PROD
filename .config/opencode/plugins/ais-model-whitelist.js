// AIS V2 plugin: ограничение списка моделей (V2-замена V1 provider.*.whitelist).
// Диагностика пишется в ~/.config/opencode/whitelist-debug.log
import fs from "node:fs"
import os from "node:os"
import path from "node:path"

const debugFile = path.join(os.homedir(), ".config", "opencode", "whitelist-debug.log")
function log(msg) {
  try { fs.appendFileSync(debugFile, `[${new Date().toISOString()}] ${msg}\n`, "utf8") } catch (e) {}
}

const WHITELIST = {
  google: [
    "gemini-3.6-flash",
    "gemini-3.5-flash",
    "gemini-3.1-pro",
  ],
  opencode: [
    "deepseek-v4-pro",
    "deepseek-v4-flash",
    "deepseek-v4.1-flash",
    "kimi-k3",
    "kimi-k2.6",
    "glm-5.3",
    "glm-5.2",
    "glm-5.1",
    "glm-5.3-flash",
    "minimax-m3",
    "minimax-m2.7",
    "qwen3.8-flash",
    "mimo-v2.6-flash-free",
    "mimo-v2.5-free",
    "nemotron-3-ultra-free",
    "nemotron-3.5-lightning-free",
    "big-pickle",
  ],
  "opencode-go": [
    "deepseek-v4-flash",
    "deepseek-flash",
    "deepseek-v4-flash-vision-exp",
    "deepseek-v4.1-flash",
    "deepseek-v4-pro",
    "glm-5.3-flash",
    "glm-5.3",
    "glm-5.2",
    "kimi-k2.7-code",
    "kimi-k3",
    "minimax-m3",
    "mimo-v2.6-flash",
    "mimo-v2.6-pro",
    "mimo-v2.5",
    "mimo-v2.5-pro",
    "qwen3.8-flash",
    "qwen3.8-max",
    "qwen3.7-plus",
    "longcat-2.0",
    "longcat-2.5-preview-free",
    "space-bunny-free",
    "hy3",
  ],
}

export default {
  id: "ais-model-whitelist",
  async setup(ctx) {
    try {
      log("setup: старт, location=" + (ctx.location && ctx.location.directory))
      await ctx.model.transform((editor) => {
        try {
          const all = editor.list()
          log("transform: всего моделей " + all.length)
          const byProv = {}
          for (const m of all) {
            const pid = m.providerID || (m.id || "").split("/")[0]
            byProv[pid] = (byProv[pid] || 0) + 1
          }
          log("transform: по провайдерам " + JSON.stringify(byProv))
          let removed = 0
          for (const m of all) {
            const pid = m.providerID || (m.id || "").split("/")[0]
            const mid = m.id || ""
            const keep = WHITELIST[pid]
            if (keep && !keep.includes(mid)) { editor.remove(pid, mid); removed++ }
          }
          log("transform: удалено " + removed)
        } catch (e) {
          log("transform ERR " + (e && e.message))
        }
      })
      log("setup: transform зарегистрирован")
    } catch (e) {
      log("setup ERR " + (e && e.message))
    }
  },
}
