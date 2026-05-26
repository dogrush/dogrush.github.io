#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PID_FILE="$ROOT_DIR/.jekyll.pid"
LOG_FILE="$ROOT_DIR/.jekyll.log"
HOST="${HOST:-localhost}"
PORT="${PORT:-4000}"
LIVE_RELOAD="${LIVE_RELOAD:-1}"
LIVERELOAD_PORT="${LIVERELOAD_PORT:-}"

usage() {
  cat <<USAGE
Usage: $(basename "$0") [start|stop|restart|status|logs]

Commands:
  start    Start Jekyll in the background (default)
  stop     Stop the managed Jekyll process
  restart  Stop, then start
  status   Show whether the managed process is running
  logs     Follow the Jekyll log

Environment:
  HOST     Bind host (default: localhost)
  PORT     Bind port (default: 4000)
  LIVE_RELOAD       Enable LiveReload, 1 or 0 (default: 1)
  LIVERELOAD_PORT   LiveReload port (default: first free port from 35729)
USAGE
}

is_running() {
  [[ -f "$PID_FILE" ]] && kill -0 "$(cat "$PID_FILE")" 2>/dev/null
}

port_available() {
  local port="$1"

  if command -v ss >/dev/null 2>&1; then
    ! ss -ltn 2>/dev/null | awk '{print $4}' | grep -Eq "[:.]$port$"
    return
  fi

  if command -v lsof >/dev/null 2>&1; then
    ! lsof -iTCP:"$port" -sTCP:LISTEN -P -n >/dev/null 2>&1
    return
  fi

  return 0
}

choose_livereload_port() {
  if [[ -n "$LIVERELOAD_PORT" ]]; then
    echo "$LIVERELOAD_PORT"
    return
  fi

  for port in {35729..35749}; do
    if port_available "$port"; then
      echo "$port"
      return
    fi
  done

  echo "No free LiveReload port found in 35729..35749." >&2
  exit 1
}

start_server() {
  cd "$ROOT_DIR"

  if is_running; then
    echo "Jekyll is already running with PID $(cat "$PID_FILE")."
    echo "URL: http://$HOST:$PORT"
    return
  fi

  rm -f "$PID_FILE"
  jekyll_args=(serve -H "$HOST" -P "$PORT")
  if [[ "$LIVE_RELOAD" != "0" ]]; then
    selected_livereload_port="$(choose_livereload_port)"
    jekyll_args+=(-l --livereload-port "$selected_livereload_port")
  fi

  echo "Starting Jekyll at http://$HOST:$PORT ..."
  if [[ "$LIVE_RELOAD" != "0" ]]; then
    echo "LiveReload port: $selected_livereload_port"
  fi
  nohup bundle exec jekyll "${jekyll_args[@]}" >"$LOG_FILE" 2>&1 &
  echo "$!" >"$PID_FILE"

  for _ in {1..10}; do
    if ! is_running; then
      echo "Jekyll failed to start. Recent log output:"
      tail -n 40 "$LOG_FILE" 2>/dev/null || true
      rm -f "$PID_FILE"
      exit 1
    fi

    if grep -q "Server address:" "$LOG_FILE" 2>/dev/null; then
      echo "Started Jekyll with PID $(cat "$PID_FILE")."
      echo "URL: http://$HOST:$PORT"
      echo "Log: $LOG_FILE"
      return
    fi

    sleep 0.5
  done

  echo "Jekyll process is running with PID $(cat "$PID_FILE"), but the server did not become ready yet."
  echo "Check the log with: $(basename "$0") logs"
}

stop_server() {
  if ! is_running; then
    echo "No managed Jekyll process is running."
    rm -f "$PID_FILE"
    return
  fi

  pid="$(cat "$PID_FILE")"
  echo "Stopping Jekyll PID $pid ..."
  kill "$pid"

  for _ in {1..10}; do
    if ! kill -0 "$pid" 2>/dev/null; then
      rm -f "$PID_FILE"
      echo "Stopped."
      return
    fi
    sleep 0.5
  done

  echo "Process did not stop cleanly; sending SIGKILL."
  kill -9 "$pid" 2>/dev/null || true
  rm -f "$PID_FILE"
}

status_server() {
  if is_running; then
    echo "Jekyll is running with PID $(cat "$PID_FILE")."
    echo "URL: http://$HOST:$PORT"
    echo "Log: $LOG_FILE"
  else
    echo "Jekyll is not running under this script."
    rm -f "$PID_FILE"
  fi
}

case "${1:-start}" in
  start)
    start_server
    ;;
  stop)
    stop_server
    ;;
  restart)
    stop_server
    start_server
    ;;
  status)
    status_server
    ;;
  logs)
    touch "$LOG_FILE"
    tail -f "$LOG_FILE"
    ;;
  -h|--help|help)
    usage
    ;;
  *)
    usage
    exit 1
    ;;
esac
