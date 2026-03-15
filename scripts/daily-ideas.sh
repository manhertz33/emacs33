#!/bin/bash
# daily-ideas.sh — Fetch HN trends and generate app ideas into inbox.org

INBOX=~/org/inbox.org
GEMINI_KEY="${GEMINI_API_KEY}"
GEMINI_URL="https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$GEMINI_KEY"

# --- Fetch top 10 Hacker News story titles ---
HN_IDS=$(curl -s "https://hacker-news.firebaseio.com/v0/topstories.json" \
  | python3 -c "import json,sys; print('\n'.join(map(str, json.load(sys.stdin)[:10])))")

TITLES=""
while IFS= read -r id; do
  title=$(curl -s "https://hacker-news.firebaseio.com/v0/item/${id}.json" \
    | python3 -c "import json,sys; d=json.load(sys.stdin); print(d.get('title',''))" 2>/dev/null)
  [ -n "$title" ] && TITLES="$TITLES- $title\n"
done <<< "$HN_IDS"

# --- Ask Gemini to generate ideas ---
PROMPT="Here are today's trending topics on Hacker News:\n${TITLES}\nBased on these trends, generate 5 creative and practical app or web ideas. For each:\n- Name\n- One sentence description\n- Core feature\n- Suggested tech stack\n\nBe concise and original."

PAYLOAD=$(python3 -c "
import json, sys
prompt = sys.argv[1]
print(json.dumps({'contents': [{'parts': [{'text': prompt}]}]}))
" "$PROMPT")

IDEAS=$(curl -s -X POST "$GEMINI_URL" \
  -H "Content-Type: application/json" \
  -d "$PAYLOAD" \
  | python3 -c "
import json, sys
data = json.load(sys.stdin)
print(data['candidates'][0]['content']['parts'][0]['text'])
" 2>/dev/null)

if [ -z "$IDEAS" ]; then
  echo "Error: Gemini returned no output." >&2
  exit 1
fi

# --- Append to inbox.org ---
DATE=$(date "+%Y-%m-%d %a")
TIMESTAMP="[$(date '+%Y-%m-%d %a %H:%M')]"

cat >> "$INBOX" << EOF

* App Ideas — $DATE                                                     :ideas:
:PROPERTIES:
:CREATED: $TIMESTAMP
:END:

$IDEAS
EOF

echo "Done — ideas added to $INBOX"
