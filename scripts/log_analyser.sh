#!/bin/bash
# Log analyser - quickly parse and summarise common error patterns
# Useful during incident triage to identify top errors fast
set -euo pipefail

usage() {
    echo "Usage: $0 <logfile> [--top N] [--since PATTERN]"
    echo "  --top N        Show top N error patterns (default: 10)"
    echo "  --since PATTERN  Only analyse lines after this pattern (e.g. timestamp)"
    exit 1
}

LOGFILE="${1:-}"
TOP=10
SINCE=""

[ -z "$LOGFILE" ] && usage
[ ! -f "$LOGFILE" ] && echo "Error: $LOGFILE not found" && exit 1

shift
while [[ $# -gt 0 ]]; do
    case $1 in
        --top) TOP="$2"; shift 2 ;;
        --since) SINCE="$2"; shift 2 ;;
        *) usage ;;
    esac
done

echo "=== Log Analysis: $(basename "$LOGFILE") ==="
echo "Total lines: $(wc -l < "$LOGFILE")"

if [ -n "$SINCE" ]; then
    INPUT=$(sed -n "/$SINCE/,\$p" "$LOGFILE")
    echo "Analysing from: $SINCE"
else
    INPUT=$(cat "$LOGFILE")
fi

echo ""
echo "=== Top $TOP Error Patterns ==="
echo "$INPUT" | grep -iE "error|exception|fail|fatal|critical" | \
    sed 's/[0-9]\{4\}-[0-9]\{2\}-[0-9]\{2\}[T ][0-9:.]*//g' | \
    sed 's/[0-9a-f]\{8\}-[0-9a-f-]\{36\}/<uuid>/g' | \
    sort | uniq -c | sort -rn | head -"$TOP"

echo ""
echo "=== Error Count by Level ==="
for level in ERROR WARN FATAL CRITICAL; do
    count=$(echo "$INPUT" | grep -ci "$level" 2>/dev/null || echo 0)
    echo "  $level: $count"
done

echo ""
echo "=== Timeline (errors per minute, last 10) ==="
echo "$INPUT" | grep -iE "error|exception|fail" | \
    grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2}[T ][0-9]{2}:[0-9]{2}' | \
    sort | uniq -c | tail -10
