#!/bin/bash
# Double-click this file in Finder to start Job Tracker and open it in the browser.
cd "$(dirname "$0")" || exit 1

PORT=8000
# If port 8000 is held by an old Job Tracker server, stop it.
# If something else uses it, leave it alone and pick the next free port.
for pid in $(lsof -ti tcp:$PORT 2>/dev/null); do
  if ps -p "$pid" -o command= | grep -q "uvicorn"; then
    echo "Stopping old Job Tracker server (PID $pid)..."
    kill "$pid"
    sleep 1
  fi
done
while lsof -ti tcp:$PORT >/dev/null 2>&1; do PORT=$((PORT + 1)); done

source .venv/bin/activate || { echo "Virtual environment not found (.venv)."; read -r; exit 1; }

URL="http://127.0.0.1:$PORT"
echo "Job Tracker: $URL  (close this window to stop the server)"
# Open the browser once the server answers.
( for _ in $(seq 1 30); do curl -s -o /dev/null "$URL" && open "$URL" && break; sleep 0.5; done ) &
uvicorn app:app --port "$PORT"
