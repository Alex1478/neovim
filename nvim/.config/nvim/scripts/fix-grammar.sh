#!/usr/bin/env bash
# Fix grammar / improve a piece of text using a cheap Anthropic model.
#
#   usage: fix-grammar.sh <grammar|improve>
#
# Reads the text to correct on stdin, writes the corrected text on stdout.
# Any error message goes to stderr and the script exits non-zero, so callers can
# tell "the model rewrote your text" apart from "something went wrong".
#
# Environment:
#   ANTHROPIC_API_KEY  required; set it in ~/.zshrc.secrets (never in this repo)
#   GRAMMAR_MODEL      optional; overrides the default model id
#
# Written to be compatible with the ancient bash 3.2 macOS ships by default.
set -euo pipefail

MODEL="${GRAMMAR_MODEL:-claude-haiku-4-5}"
API_URL="https://api.anthropic.com/v1/messages"

die() {
  echo "fix-grammar: $1" >&2
  exit 1
}

mode="${1:-}"
case "$mode" in
  grammar | improve) ;;
  "") die "missing mode argument (expected 'grammar' or 'improve')" ;;
  *) die "unknown mode '$mode' (expected 'grammar' or 'improve')" ;;
esac

command -v curl >/dev/null 2>&1 || die "curl not found in PATH"
command -v jq >/dev/null 2>&1 || die "jq not found in PATH (brew install jq)"
[ -n "${ANTHROPIC_API_KEY:-}" ] || die "ANTHROPIC_API_KEY is not set (add it to ~/.zshrc.secrets)"

COMMON_RULES='Output ONLY the corrected text. Do not add any preamble, explanation, quotes, or markdown code fences. Preserve the original leading and trailing whitespace, indentation, and line breaks. Preserve markdown syntax, code, URLs, and comment markers (such as // or #) exactly. If the text is already fine, output it unchanged.'

if [ "$mode" = "grammar" ]; then
  SYSTEM_PROMPT="You are a meticulous copy editor. Fix spelling, grammar, punctuation, and capitalization mistakes in the user's text. Make the smallest possible change: do not reword, do not restructure sentences, and do not change the author's vocabulary, tone, or style. $COMMON_RULES"
else
  SYSTEM_PROMPT="You are a meticulous copy editor. Fix spelling, grammar, punctuation, and capitalization mistakes in the user's text, and also improve its clarity, concision, and flow. Keep the author's voice and meaning intact; do not add new information or opinions. $COMMON_RULES"
fi

# jq -Rs slurps stdin as a single JSON string, which escapes quotes, backslashes,
# newlines and unicode correctly.
body="$(
  jq -Rs \
    --arg model "$MODEL" \
    --arg system "$SYSTEM_PROMPT" \
    '{
      model: $model,
      max_tokens: 8192,
      temperature: 0,
      system: $system,
      messages: [{ role: "user", content: . }]
    }'
)"

response="$(
  curl -sS --max-time 60 "$API_URL" \
    -H "x-api-key: $ANTHROPIC_API_KEY" \
    -H "anthropic-version: 2023-06-01" \
    -H "content-type: application/json" \
    --data-binary "$body"
)" || die "request to the Anthropic API failed"

[ -n "$response" ] || die "empty response from the Anthropic API"

if ! echo "$response" | jq -e . >/dev/null 2>&1; then
  die "could not parse the Anthropic API response: $response"
fi

if echo "$response" | jq -e 'has("error")' >/dev/null 2>&1; then
  die "$(echo "$response" | jq -r '.error.message // "unknown API error"')"
fi

text="$(echo "$response" | jq -r '[.content[]? | select(.type == "text") | .text] | join("")')"

[ -n "$text" ] || die "the model returned no text"

printf '%s' "$text"
