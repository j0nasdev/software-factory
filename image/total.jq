# Fasst alle Abschlusszeilen ("type": "result") eines Laufs zu einer Gesamtzeile zusammen.
# Wird im Pocock-Bau gebraucht, weil dort mehrere Claude-Aufrufe nacheinander laufen.
# Aufruf: jq -s -c -f total.jq claude.jsonl

# Tokens eines einzelnen Aufrufs:
# bevorzugt modelUsage (pro Modell, inkl. Sub-Agents), sonst usage (nur Hauptverlauf)
def tokens:
  if ((.modelUsage // {}) | length) > 0 then
    [.modelUsage[]] | {
      input:      (map(.inputTokens // 0) | add),
      output:     (map(.outputTokens // 0) | add),
      cacheWrite: (map(.cacheCreationInputTokens // 0) | add),
      cacheRead:  (map(.cacheReadInputTokens // 0) | add)
    }
  else {
      input:      (.usage.input_tokens // 0),
      output:     (.usage.output_tokens // 0),
      cacheWrite: (.usage.cache_creation_input_tokens // 0),
      cacheRead:  (.usage.cache_read_input_tokens // 0)
    }
  end;

[.[] | select(.type == "result")]
| {
    type: "result",
    subtype: "factory-total",
    is_error:       (map(.is_error // false) | any),
    num_turns:      (map(.num_turns // 0) | add // 0),
    duration_ms:    (map(.duration_ms // 0) | add // 0),
    total_cost_usd: (map(.total_cost_usd // 0) | add // 0),
    factory_tokens: (map(tokens) | {
      input:      (map(.input) | add // 0),
      output:     (map(.output) | add // 0),
      cacheWrite: (map(.cacheWrite) | add // 0),
      cacheRead:  (map(.cacheRead) | add // 0)
    }),
    result: (last.result // "")
  }
