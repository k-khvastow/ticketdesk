// pii-guard: OpenCode V2 Server-Plugin (geprüft 2.3.2, 06.12.2026). GERÜST für Block 8: die Regeln für EMAIL und IBAN fehlen noch.
// Aktivieren: cp -r kurs/plugins/pii-guard .opencode/plugins/   (OpenCode lädt jeden Ordner in .opencode/plugins/ automatisch)
// - blocks tool calls whose INPUT carries secrets (keys, tokens, private keys)
// - redacts e-mails / IBANs / secrets in tool INPUT for outbound tools (webfetch, websearch, MCP)
// - redacts e-mails / IBANs / secrets in tool OUTPUT before the model sees it
// - optionally redacts the user's prompt before it is persisted
import { Plugin } from "@opencode/plugin"

type Kind = "email" | "iban" | "secret"
type Rule = { kind: Kind; label: string; re: RegExp; check?: (m: string) => boolean }

// ISO 13616 mod-97 check keeps random "DE12 ..." strings from matching
const ibanOk = (raw: string) => {
  const s = raw.replace(/\s+/g, "").toUpperCase()
  if (s.length < 15 || s.length > 34) return false
  const moved = s.slice(4) + s.slice(0, 4)
  const digits = moved.replace(/[A-Z]/g, (c) => String(c.charCodeAt(0) - 55))
  let rest = 0
  for (const d of digits) rest = (rest * 10 + Number(d)) % 97
  return rest === 1
}

const RULES: Rule[] = [
  { kind: "secret", label: "PRIVATE_KEY", re: /-----BEGIN [A-Z ]*PRIVATE KEY-----[\s\S]*?-----END [A-Z ]*PRIVATE KEY-----/g },
  { kind: "secret", label: "AWS_KEY", re: /\b(?:AKIA|ASIA)[0-9A-Z]{16}\b/g },
  { kind: "secret", label: "GITHUB_TOKEN", re: /\b(?:gh[pousr]_[A-Za-z0-9]{36,}|github_pat_[A-Za-z0-9_]{60,})\b/g },
  { kind: "secret", label: "SLACK_TOKEN", re: /\bxox[abprs]-[A-Za-z0-9-]{10,}\b/g },
  { kind: "secret", label: "API_KEY", re: /\bsk-(?:ant-|proj-)?[A-Za-z0-9_-]{20,}\b/g },
  { kind: "secret", label: "JWT", re: /\beyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\b/g },
  { kind: "secret", label: "BEARER", re: /\bBearer\s+[A-Za-z0-9._~+/-]{20,}=*/g },
  // TODO Block 8: hier zwei Regeln einfügen (EMAIL, IBAN), Copy-Block im Workbook
]

function redactString(text: string, kinds: ReadonlySet<Kind>, hits: Map<string, number>) {
  let out = text
  for (const rule of RULES) {
    if (!kinds.has(rule.kind)) continue
    out = out.replace(rule.re, (m) => {
      if (rule.check && !rule.check(m)) return m
      hits.set(rule.label, (hits.get(rule.label) ?? 0) + 1)
      return `[${rule.label}_REDACTED]`
    })
  }
  return out
}

// Deep-walk any JSON-ish value and redact every string in it
function redactDeep(value: unknown, kinds: ReadonlySet<Kind>, hits: Map<string, number>): unknown {
  if (typeof value === "string") return redactString(value, kinds, hits)
  if (Array.isArray(value)) return value.map((v) => redactDeep(v, kinds, hits))
  if (value && typeof value === "object") {
    const copy: Record<string, unknown> = {}
    for (const [k, v] of Object.entries(value)) copy[k] = redactDeep(v, kinds, hits)
    return copy
  }
  return value
}

const ALL: ReadonlySet<Kind> = new Set<Kind>(["email", "iban", "secret"])
const SECRETS: ReadonlySet<Kind> = new Set<Kind>(["secret"])
const BUILTIN = new Set(["read", "write", "edit", "patch", "glob", "grep", "shell", "todowrite", "question", "skill", "subagent", "execute", "webfetch", "websearch"])

export default Plugin.define({
  id: "hafenblick.pii-guard",
  async setup(ctx) {
    const opt = ctx.options as {
      mode?: "block" | "redact" // what to do with secrets in tool input (default block)
      outbound?: string[] // tools whose input is redacted for PII (default webfetch, websearch, all MCP tools)
      redactPrompts?: boolean // also rewrite the user prompt before it is stored (default false)
    }
    const mode = opt.mode ?? "block"
    const outbound = new Set(opt.outbound ?? ["webfetch", "websearch"])
    // MCP tools are named <server>_<tool>; treat every non-built-in tool as outbound
    const isOutbound = (tool: string) => outbound.has(tool) || !BUILTIN.has(tool)

    // 1) BEFORE: block secrets, redact PII for outbound tools
    await ctx.tool.hook("execute.before", (event) => {
      const hits = new Map<string, number>()
      const cleaned = redactDeep(event.input, SECRETS, hits)
      if (hits.size > 0 && mode === "block") {
        // Throwing rejects ONLY this call; the model receives the message as a tool error and continues.
        throw new Error(
          `pii-guard blocked ${event.tool}: input contains ${[...hits.keys()].join(", ")}. ` +
            `Do not pass credentials to tools; reference them via environment variables instead.`,
        )
      }
      if (hits.size > 0) event.input = cleaned
      if (isOutbound(event.tool)) event.input = redactDeep(event.input, ALL, new Map())
    })

    // 2) AFTER: scrub tool output (content shown to the model + structured output)
    await ctx.tool.hook("execute.after", (event) => {
      if (event.status !== "completed") return
      const hits = new Map<string, number>()
      const r = event.result
      event.result = {
        ...r,
        ...(r.content === undefined ? {} : { content: redactDeep(r.content, ALL, hits) as typeof r.content }),
        ...(r.output === undefined ? {} : { output: redactDeep(r.output, ALL, hits) }),
        ...(hits.size === 0 ? {} : { metadata: { ...r.metadata, piiGuard: Object.fromEntries(hits) } }),
      }
      if (hits.size > 0) console.error(`[pii-guard] ${event.tool} ${event.id}: redacted ${JSON.stringify(Object.fromEntries(hits))}`)
    })

    // 3) PROMPT: optionally scrub what the user typed (becomes the persisted user message)
    if (opt.redactPrompts) {
      await ctx.session.hook("prompt", (event) => {
        event.prompt.text = redactString(event.prompt.text, ALL, new Map())
      })
    }
  },
})
