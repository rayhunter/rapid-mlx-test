#!/usr/bin/env bash
set -euo pipefail

VENV=".venv-rapid-mlx"
MODEL="${1:-qwen3.5-9b}"
PORT="${PORT:-8000}"
LOG_FILE="${LOG_FILE:-/tmp/rapid-mlx.log}"
READY_TIMEOUT="${READY_TIMEOUT:-180}"
TAIL_LINES="${TAIL_LINES:-80}"

if [[ ! -x "$VENV/bin/rapid-mlx" ]]; then
  echo "ERROR: $VENV/bin/rapid-mlx not found or not executable." >&2
  exit 1
fi

print_recent_logs() {
  if [[ -f "$LOG_FILE" ]]; then
    echo "--- Last ${TAIL_LINES} lines of ${LOG_FILE} ---" >&2
    tail -n "$TAIL_LINES" "$LOG_FILE" >&2 || true
    echo "--- End of log excerpt ---" >&2
  else
    echo "No log file found at ${LOG_FILE}" >&2
  fi
}

fail() {
  echo "ERROR: $*" >&2
  print_recent_logs
  exit 1
}

"$VENV/bin/rapid-mlx" serve "$MODEL" --port "$PORT" >"$LOG_FILE" 2>&1 &
SERVER_PID=$!

cleanup() {
  kill "$SERVER_PID" 2>/dev/null || true
}
trap cleanup EXIT

# Wait for server readiness
ready=0
for ((i = 1; i <= READY_TIMEOUT; i++)); do
  if ! kill -0 "$SERVER_PID" 2>/dev/null; then
    fail "rapid-mlx exited before becoming ready."
  fi
  if curl -fsS "http://127.0.0.1:${PORT}/v1/models" >/dev/null 2>&1; then
    ready=1
    break
  fi
  sleep 1
done
if [[ "$ready" -ne 1 ]]; then
  fail "Timed out after ${READY_TIMEOUT}s waiting for rapid-mlx on port ${PORT}."
fi

# Test inference
response="$(
  curl -fsS "http://127.0.0.1:${PORT}/v1/chat/completions" \
    -H "Content-Type: application/json" \
    -d "{
      \"model\": \"${MODEL}\",
      \"messages\": [{\"role\": \"user\", \"content\": \"Reply with exactly: rapid-mlx works\"}],
      \"temperature\": 0,
      \"max_tokens\": 20
    }"
)" || fail "Inference request failed."

printf '%s\n' "$response"
