#!/bin/bash
# Restart the bot: stop the running copy, then start a new one in the background.

SCRIPT_NAME="best_instagram_downloader.py"

# The repository directory is where this script lives
SCRIPT_DIR=$(dirname "$(realpath "$0")")
cd "$SCRIPT_DIR"

# The bot's PID is saved here at start, so a restart stops exactly that process.
PID_FILE="$SCRIPT_DIR/best-instagram-downloader.pid"
BOT_COMMAND="python3 $SCRIPT_NAME"

# Use the saved PID only if it still runs this bot (Linux reuses PIDs).
# Without one (first run, or the file was lost), match the whole command line
# exactly, so editors, shells or log viewers that mention the name are never hit.
echo "Finding and stopping the existing process..."
PIDS=""
if [ -f "$PID_FILE" ]; then
    SAVED_PID=$(cat "$PID_FILE")
    if [ "$(ps -o args= -p "$SAVED_PID" 2>/dev/null)" = "$BOT_COMMAND" ]; then
        PIDS="$SAVED_PID"
    fi
fi
if [ -z "$PIDS" ]; then
    PIDS=$(pgrep -x -f "$BOT_COMMAND" || true)
fi
if [ -n "$PIDS" ]; then
    echo "Stopping process(es): $PIDS"
    # shellcheck disable=SC2086
    kill $PIDS 2>/dev/null || true
    # Give it up to 10 seconds to exit cleanly, then force it.
    for _ in $(seq 10); do
        # shellcheck disable=SC2086
        kill -0 $PIDS 2>/dev/null || break
        sleep 1
    done
    # shellcheck disable=SC2086
    kill -9 $PIDS 2>/dev/null || true
else
    echo "No running process found."
fi
rm -f "$PID_FILE"

# Start the bot with the virtual environment's Python
echo "Starting the script..."
# shellcheck disable=SC1091
source "$SCRIPT_DIR/venv/bin/activate"
nohup python3 "$SCRIPT_NAME" > /dev/null 2>&1 &
echo $! > "$PID_FILE"

echo "Script restarted successfully."
