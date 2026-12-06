// hallo: das kleinste sinnvolle Plugin (OpenCode 2.3.2). Ein Werkzeug und ein Hook.
import { Plugin } from "@opencode/plugin"
import { readFile } from "node:fs/promises"
import path from "node:path"

export default Plugin.define({
  id: "hafenblick.hallo",
  async setup(ctx) {
    // 1) Ein eigenes Werkzeug: das Modell sieht es als "hafen_tickets_zaehlen"
    await ctx.tool.transform((editor) => {
      editor.add({
        name: "tickets_zaehlen",
        description: "Zählt die Tickets in data/tickets.csv, optional nur einen Status (offen, geschlossen)",
        input: {
          type: "object",
          properties: { status: { type: "string", description: "z. B. offen" } },
          additionalProperties: false,
        },
        options: { namespace: "hafen", codemode: false },
        execute: async (input) => {
          const { status } = input as { status?: string }
          const csv = await readFile(path.join(ctx.location.directory, "data/tickets.csv"), "utf8")
          const zeilen = csv.trim().split(/\r?\n/).slice(1)
          const treffer = status ? zeilen.filter((z) => z.endsWith("," + status)) : zeilen
          return { content: `${treffer.length} Tickets${status ? " mit Status " + status : ""}` }
        },
      })
    })

    // 2) Ein Hook: läuft vor JEDEM Werkzeug-Aufruf. Werfen = dieser eine Aufruf wird abgelehnt.
    await ctx.tool.hook("execute.before", (event) => {
      if (event.tool === "read" && String((event.input as { path?: string }).path).endsWith(".csv.bak"))
        throw new Error("hallo: Sicherungskopien liest der Agent nicht")
    })
  },
})
