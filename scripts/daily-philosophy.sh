#!/bin/bash
# daily-philosophy.sh — Generate daily philosophical prompts inspired by user's influences

PHILOSOPHY_FILE=~/org/philosophy.org
ANTHROPIC_KEY="${ANTHROPIC_API_KEY}"
CLAUDE_URL="https://api.anthropic.com/v1/messages"

PROMPT="You are a philosophical guide deeply versed in the works of Joe Dispenza, Neville Goddard, Robert Greene (especially Mastery and 48 Laws of Power), and the philosophy of Fight Club (Chuck Palahniuk).

Generate today's philosophical morning transmission with the following sections:

1. **Question to sit with** — One deep question about identity, consciousness, or reality to meditate on all day
2. **Thought to dissolve** — One limiting belief or unconscious program to become aware of and release today
3. **Greene's Mastery insight** — One principle from Robert Greene's Mastery applied to today's self-development
4. **Goddard/Dispenza consciousness prompt** — One awareness exercise about how your inner state is creating your outer reality
5. **The shadow truth** — One uncomfortable Fight Club-style truth about modern life or the self

Keep each section to 2-4 sentences. Be direct, penetrating, and transformative. No fluff."

PAYLOAD=$(python3 -c "
import json, sys
prompt = sys.argv[1]
print(json.dumps({
  'model': 'claude-sonnet-4-6',
  'max_tokens': 1024,
  'messages': [{'role': 'user', 'content': prompt}]
}))
" "$PROMPT")

CONTENT=$(curl -s -X POST "$CLAUDE_URL" \
  -H "Content-Type: application/json" \
  -H "x-api-key: $ANTHROPIC_KEY" \
  -H "anthropic-version: 2023-06-01" \
  -d "$PAYLOAD" \
  | python3 -c "
import json, sys
data = json.load(sys.stdin)
print(data['content'][0]['text'])
" 2>/dev/null)

if [ -z "$CONTENT" ]; then
  echo "Error: Claude returned no output." >&2
  exit 1
fi

DATE=$(date "+%Y-%m-%d %a")
TIMESTAMP="[$(date '+%Y-%m-%d %a %H:%M')]"

# Create file with header if it doesn't exist
if [ ! -f "$PHILOSOPHY_FILE" ]; then
  cat > "$PHILOSOPHY_FILE" << HEADER
#+title: Daily Philosophy
#+date: $(date '+%Y-%m-%d')

HEADER
fi

cat >> "$PHILOSOPHY_FILE" << EOF

* $DATE                                                          :philosophy:
:PROPERTIES:
:CREATED: $TIMESTAMP
:END:

$CONTENT

[[elisp:(org-capture nil "p")][✦ Answer today's questions →]]
EOF

echo "Done — philosophy added to $PHILOSOPHY_FILE"
