# DevOps Toolkit

A collection of practical DevOps automation scripts and tools I use in day-to-day platform operations.

## Structure

```
scripts/       - Python and Bash automation scripts
k8s/           - Kubernetes manifests and helpers
monitoring/    - Prometheus alerting rules and Grafana dashboards
ci-cd/         - Jenkins pipeline templates and CI/CD patterns
```

## Scripts

### Health Check (`scripts/health_check.py`)
Multi-endpoint health checker with configurable thresholds, timeout handling, and structured output. Useful for preflight checks before deployments or maintenance windows.

### Log Analyser (`scripts/log_analyser.sh`)
Bash script to quickly parse and summarise common error patterns from application logs. Helps during incident triage.

### Credential Rotation Checker (`scripts/cred_rotation_check.py`)
Checks for expiring credentials and tokens, alerts before they cause authentication failures.

## Kubernetes

### Pod Troubleshooting (`k8s/troubleshoot-pod.sh`)
Quick diagnostic script for pods in CrashLoopBackOff or pending state.

## Monitoring

### Prometheus Alert Rules (`monitoring/alert_rules.yml`)
Battle-tested alerting rules for platform reliability - covering availability, latency, error rates, and resource saturation.

## CI/CD

### Jenkinsfile Template (`ci-cd/Jenkinsfile.template`)
Reusable Jenkins pipeline template with quality gates, parallel stages, and notification patterns.

## About

These tools reflect patterns I've used managing CI/CD platforms for 200+ engineers, operating Kubernetes clusters, and running incident response for distributed teams. Built from real operational needs, not tutorials.

## Tech Stack

- Python 3
- Bash
- Kubernetes
- Prometheus / Grafana
- Jenkins

## License

MIT
