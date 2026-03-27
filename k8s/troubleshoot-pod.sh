#!/bin/bash
# Quick diagnostic for pods in CrashLoopBackOff or Pending state
set -euo pipefail

NAMESPACE="${1:-default}"

echo "=== Pod Troubleshooter - Namespace: $NAMESPACE ==="
echo ""

echo "--- Unhealthy Pods ---"
kubectl get pods -n "$NAMESPACE" --field-selector=status.phase!=Running,status.phase!=Succeeded 2>/dev/null || echo "No unhealthy pods found"

echo ""
echo "--- CrashLoopBackOff Pods ---"
CRASH_PODS=$(kubectl get pods -n "$NAMESPACE" -o json 2>/dev/null | \
    python3 -c "
import json,sys
data=json.load(sys.stdin)
for pod in data.get('items',[]):
    for cs in pod.get('status',{}).get('containerStatuses',[]):
        w = cs.get('state',{}).get('waiting',{})
        if w.get('reason') == 'CrashLoopBackOff':
            print(pod['metadata']['name'])
" 2>/dev/null)

if [ -n "$CRASH_PODS" ]; then
    for pod in $CRASH_PODS; do
        echo ""
        echo "Pod: $pod"
        echo "  Last restart reason:"
        kubectl get pod "$pod" -n "$NAMESPACE" -o jsonpath='{.status.containerStatuses[0].lastState.terminated.reason}' 2>/dev/null
        echo ""
        echo "  Recent logs (last 20 lines):"
        kubectl logs "$pod" -n "$NAMESPACE" --tail=20 --previous 2>/dev/null || kubectl logs "$pod" -n "$NAMESPACE" --tail=20 2>/dev/null || echo "  No logs available"
        echo ""
        echo "  Events:"
        kubectl get events -n "$NAMESPACE" --field-selector=involvedObject.name="$pod" --sort-by='.lastTimestamp' 2>/dev/null | tail -5
    done
else
    echo "No CrashLoopBackOff pods found"
fi

echo ""
echo "--- Pending Pods ---"
PENDING=$(kubectl get pods -n "$NAMESPACE" --field-selector=status.phase=Pending -o name 2>/dev/null)
if [ -n "$PENDING" ]; then
    for pod in $PENDING; do
        echo "  $pod"
        kubectl describe "$pod" -n "$NAMESPACE" 2>/dev/null | grep -A5 "Events:" | tail -5
    done
else
    echo "No pending pods"
fi

echo ""
echo "--- Resource Usage ---"
kubectl top pods -n "$NAMESPACE" --sort-by=cpu 2>/dev/null | head -10 || echo "Metrics server not available"
