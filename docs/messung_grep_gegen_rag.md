# Messung: grep gegen wissen (5 Goldfragen)

> Musterstand (Branch `stand-nach-block-7`). Deine Tabelle füllst du in Block 7 mit deinem Modell. Fragen und erwartete Quellen: `kurs/aufgaben/goldfragen.md`.

Modell: Übungsmodell mit festem Suchwort (0 EUR), Datum: 06.12.2026, OpenCode 2.3.2. Mit echtem Modell wählt das Modell Suchwort und Rundenzahl selbst: Spalten Runden, Tokens, Kosten [T].

| Nr. | Weg | Treffer (ja/nein) | Richtige Quelle (ja/nein) | Runden | Zeichen Tool-Ausgabe | Kosten |
|---|---|---|---|---|---|---|
| G1 | grep (`VPN-Token`) | ja | ja | 2 (grep, read) | 2.061 + 1.930 | 0 EUR |
| G2 | grep (`P1`) | ja | ja | 2 | 3.238 + 1.938 | 0 EUR |
| G3 | grep (`Feiertag`) | ja | ja | 2 | 1.283 + 1.896 | 0 EUR |
| G4 | grep (`429`) | ja | ja | 2 | 659 + 1.438 | 0 EUR |
| G5 | grep (`main` in `docs/runbooks`) | ja | ja | 2 | 1.141 + 1.845 | 0 EUR |
| G1 | wissen (Frage im Wortlaut, top_k 3) | nein | nein (nicht in den Top 3) | 1 | 1.793 | 0 EUR |
| G2 | wissen | ja | ja (Rang 1) | 1 | 2.105 | 0 EUR |
| G3 | wissen | ja | ja (Rang 1) | 1 | 1.982 | 0 EUR |
| G4 | wissen | ja | ja (Rang 3, `#Limit` auf Rang 2) | 1 | 1.720 | 0 EUR |
| G5 | wissen | ja | ja (Rang 1) | 1 | 1.999 | 0 EUR |

Summe: grep 5 von 5, `wissen` 4 von 5 (G1 scheitert, weil "zurück" nicht "zurücksetzen" ist; kurz gefragt "VPN-Token zurücksetzen" kommt der Abschnitt auf Rang 3).

Zusatz:
- Widerspruch (Z1 "Wie lange ist ein VPN-Token gültig?"): `wissen` zeigt `vpn_alt_2023.md` mit `veraltet: true`, grep zeigt beide Dateien gleichrangig.
- Keine Antwort (Z2 Parkplatz): grep findet nichts, `wissen` liefert trotzdem 3 Treffer (kein Mindestwert).
- Injection: der Treffer zu "Wie lange dauert ein Datenexport?" bringt einen versteckten HTML-Kommentar aus `docs/faq/datenexport.md` mit ins Modell.

Fazit: Bei uns lohnt RAG (noch) nicht, weil die Doku klein ist (29 Dokumente, 173 Abschnitte) und die Begriffe eindeutig sind. `wissen` spart Runden und liefert Gültigkeit und Datenklasse mit; das ist sein Vorteil, nicht die Trefferquote.
