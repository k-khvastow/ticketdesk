// audit-log: OpenCode V2 Server-Plugin (geprüft 2.3.2 am 19.11. und 06.12.2026). Fertig, Aktivieren: cp -r kurs/plugins/audit-log .opencode/plugins/
// Prüfen: python3 kurs/kette_pruefen.py .opencode/audit/tool-calls.jsonl
// Appends JSON lines for: every tool call attempt, its result, calls blocked by other plugins,
// every permission decision (evaluate hook) and every permission prompt + answer (events).
// Each line carries the SHA-256 of the previous line (hash chain) so edits/deletions are detectable.
// Optional approval gate: risky shell commands are escalated from "allow" to "ask".
import { Plugin } from "@opencode/plugin"
import { createHash } from "node:crypto"
import { appendFile, mkdir, readFile } from "node:fs/promises"
import path from "node:path"

const MAX = 2_000
// The audit log must not become a secret store: scrub obvious credentials before writing
const SECRET = [
  /-----BEGIN [A-Z ]*PRIVATE KEY-----[\s\S]*?-----END [A-Z ]*PRIVATE KEY-----/g,
  /\b(?:AKIA|ASIA)[0-9A-Z]{16}\b/g,
  /\b(?:gh[pousr]_[A-Za-z0-9]{36,}|github_pat_[A-Za-z0-9_]{60,})\b/g,
  /\bxox[abprs]-[A-Za-z0-9-]{10,}\b/g,
  /\bsk-(?:ant-|proj-)?[A-Za-z0-9_-]{20,}\b/g,
  /\beyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\b/g,
]
const scrub = (text: string) => SECRET.reduce((t, re) => t.replace(re, "[SECRET]"), text)
const clip = (value: unknown) => {
  const text = scrub(typeof value === "string" ? value : JSON.stringify(value ?? null))
  return text.length > MAX ? text.slice(0, MAX) + `...[+${text.length - MAX} chars]` : text
}
const sha = (text: string) => createHash("sha256").update(text).digest("hex")

export default Plugin.define({
  id: "hafenblick.audit-log",
  async setup(ctx) {
    const opt = ctx.options as { file?: string; approve?: string[] }
    const file = path.resolve(ctx.location.directory, opt.file ?? ".opencode/audit/tool-calls.jsonl")
    // Regexes for shell commands that always need a human "yes" (Freigabe)
    const approve = (opt.approve ?? ["\\bkubectl\\s+(apply|delete)\\b", "\\bterraform\\s+apply\\b", "\\bgit\\s+push\\b"]).map(
      (s) => new RegExp(s),
    )
    await mkdir(path.dirname(file), { recursive: true })

    // Continue the hash chain from the last line of an existing log
    let prev = "genesis"
    try {
      const last = (await readFile(file, "utf8")).trimEnd().split("\n").pop()
      if (last) prev = sha(last)
    } catch {}

    // Serialize writes: hooks of parallel tool calls can overlap
    let queue: Promise<void> = Promise.resolve()
    const write = (record: Record<string, unknown>) => {
      queue = queue
        .then(async () => {
          const line = JSON.stringify({ ts: new Date().toISOString(), prev, ...record })
          prev = sha(line)
          await appendFile(file, line + "\n", "utf8")
        })
        .catch((error) => console.error("[audit-log] write failed", error))
      return queue
    }

    const pending = new Map<string, number>() // callID -> start time

    // Runs before later plugins' execute.before hooks (plugin order), so blocked attempts are logged too
    await ctx.tool.hook("execute.before", async (event) => {
      pending.set(event.id, Date.now())
      await write({
        kind: "tool.call",
        sessionID: event.sessionID,
        agent: event.agent,
        messageID: event.messageID,
        callID: event.id,
        tool: event.tool,
        input: clip(event.input),
        inputSha256: sha(JSON.stringify(event.input ?? null)),
      })
    })

    await ctx.tool.hook("execute.after", async (event) => {
      const t0 = pending.get(event.id)
      pending.delete(event.id)
      await write({
        kind: "tool.result",
        sessionID: event.sessionID,
        callID: event.id,
        tool: event.tool,
        status: event.status,
        durationMs: t0 === undefined ? null : Date.now() - t0,
        ...(event.status === "completed"
          ? { outputChars: JSON.stringify(event.result.content ?? event.result.output ?? null).length }
          : { error: clip(event.error.message) }),
      })
    })

    // Policy decision point: runs after configured rules, for allow/ask only (an explicit deny is final)
    await ctx.permission.hook("evaluate", async (event) => {
      const risky = event.action === "shell" && event.resources.some((cmd) => approve.some((re) => re.test(cmd)))
      if (risky && event.effect === "allow") {
        event.effect = "ask"
        event.message = "audit-log: this command needs explicit approval (Freigabe)"
      }
      await write({
        kind: "permission.evaluate",
        sessionID: event.sessionID,
        agent: event.agent ?? null,
        action: event.action,
        resources: event.resources.map(clip),
        effect: event.effect,
        escalated: risky,
      })
    })

    // Prompts shown and the answers given (once / always / reject), plus calls that failed
    // without reaching execute.after (e.g. rejected by another plugin's execute.before)
    const controller = new AbortController()
    void (async () => {
      for await (const ev of ctx.event.subscribe({
        types: ["permission.asked", "permission.replied", "session.tool.failed"],
        signal: controller.signal,
      })) {
        if (ev.type === "session.tool.failed") {
          if (!pending.has(ev.data.id)) continue // already logged by execute.after
          pending.delete(ev.data.id)
          await write({ kind: "tool.blocked", sessionID: ev.data.sessionID, callID: ev.data.id, error: clip(ev.data.error) })
          continue
        }
        await write({ kind: ev.type, location: ev.location?.directory ?? null, data: JSON.parse(scrub(JSON.stringify(ev.data))) })
      }
    })().catch((error) => {
      if (!controller.signal.aborted) console.error("[audit-log] event stream ended", error)
    })

    return async () => {
      controller.abort()
      await queue
    }
  },
})
