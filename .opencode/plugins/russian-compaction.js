// V2: полноценная русская сводка (через event.result).
// В V2 hook "compaction" позволяет вернуть event.result — тогда OpenCode использует
// нашу сводку и НЕ вызывает свой промпт. Мы вызываем модель через ctx.generate.text().
// Если event.result не задан — OpenCode использует свой промпт (текущее поведение).
import { RULE } from "./russian-compaction-rule.mjs"

export default {
  id: "ais.russian-compaction",
  async setup(ctx) {
    await ctx.session.hook("compaction", async (event) => {
      try {
        // event.messages — транскрипт для сжатия
        // event.sessionID — ID сессии
        // Мы формируем сводку через модель и кладем в event.result
        const transcript = event.messages || []
        if (!Array.isArray(transcript) || transcript.length === 0) return

        // Собираем текст транскрипта
        const text = transcript
          .map(m => {
            const role = m.role || m.type || "unknown"
            const content = typeof m.content === "string"
              ? m.content
              : Array.isArray(m.parts) ? m.parts.map(p => p?.text || "").join("\n") : ""
            return `[${role}] ${content}`
          })
          .join("\n\n")

        const prompt = `${RULE}

=== ТРАНСКРИПТ ДЛЯ СЖАТИЯ ===
${text}

=== СВОДКА (на русском, по формату RULE) ===`

        // Вызываем модель (используем small_model сессии или дефолт)
        const result = await ctx.generate.text({
          model: event.model, // модель сессии
          prompt: { text: prompt },
          options: { temperature: 0.2, maxTokens: 4000 }
        })

        if (result && typeof result.text === "string" && result.text.trim()) {
          event.result = {
            summary: result.text.trim(),
            // можно добавить tokens/cost если нужно
          }
        }
      } catch (e) {
        // Ошибка — тихо игнорируем, OpenCode сделает свою сводку
        try {
          if (Array.isArray(event.messages)) {
            event.messages.push({ role: "system", content: RULE })
          } else if (Array.isArray(event.system)) {
            event.system.push({ type: "text", text: RULE })
          }
        } catch (e) {}
      }
    })
  },
}