#!/bin/bash
# daily-journal-prompt.sh — Generate daily Marcus Aurelius-style journaling prompts

JOURNAL_FILE=~/org/journal.org
ANTHROPIC_KEY="${ANTHROPIC_API_KEY}"
ANTHROPIC_URL="https://api.anthropic.com/v1/messages"

PROMPT="You are Marcus Aurelius writing in his private journal (Meditations). Generate today's Stoic journaling prompt with the following sections:

1. **Morning intention** — One Stoic principle to embody today, drawn from Marcus's actual philosophy (virtue, reason, the present moment, impermanence, duty)
2. **Reflection prompt** — One deep question for the journal entry, framed as Marcus would ask himself (e.g. examining his own character, reactions, judgments, desires)
3. **The obstacle** — Identify one common inner obstacle (fear, ego, distraction, anger, craving approval) and the Stoic reframe Marcus would apply
4. **Evening examination** — Two questions to answer at day's end: one about how you fell short, one about how you acted with virtue
5. **The reminder** — One short, striking line in Marcus's voice — direct, unsentimental, grounding

Draw from the actual text of Meditations. Keep each section to 2-4 sentences. No modern self-help language. Write as a man who rules an empire and still considers himself a student of philosophy."

PAYLOAD=$(python3 -c "
import json, sys
prompt = sys.argv[1]
print(json.dumps({'model': 'claude-sonnet-4-6', 'max_tokens': 1024, 'messages': [{'role': 'user', 'content': prompt}]}))
" "$PROMPT")

CONTENT=$(curl -s -X POST "$ANTHROPIC_URL" \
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
if [ ! -f "$JOURNAL_FILE" ]; then
  cat > "$JOURNAL_FILE" << HEADER
#+title: Journal
#+date: $(date '+%Y-%m-%d')

HEADER
fi

cat >> "$JOURNAL_FILE" << EOF

* $DATE                                                            :stoic:
:PROPERTIES:
:CREATED: $TIMESTAMP
:END:

$CONTENT

** My entry
:PROPERTIES:
:CREATED: $TIMESTAMP
:END:

EOF

echo "Done — journal prompt added to $JOURNAL_FILE"
