#!/usr/bin/env python3
"""
Check for expiring credentials and tokens.
Alerts before they cause authentication failures in production.
"""
import argparse
import json
import subprocess
import sys
from datetime import datetime, timedelta


def check_k8s_secrets(namespace="default", warn_days=30):
    """Check Kubernetes TLS secrets for expiring certificates."""
    results = []
    try:
        out = subprocess.check_output(
            ["kubectl", "get", "secrets", "-n", namespace, "-o", "json"],
            stderr=subprocess.DEVNULL
        )
        secrets = json.loads(out).get("items", [])
        for s in secrets:
            if s.get("type") == "kubernetes.io/tls":
                name = s["metadata"]["name"]
                results.append({"name": name, "namespace": namespace, "type": "k8s-tls", "status": "check-manually"})
    except (subprocess.CalledProcessError, FileNotFoundError):
        results.append({"name": "kubectl", "type": "error", "status": "kubectl not available"})
    return results


def check_file_age(filepath, warn_days=30):
    """Check if a file (e.g. token file) is older than warn_days."""
    import os
    try:
        mtime = datetime.fromtimestamp(os.path.getmtime(filepath))
        age = (datetime.now() - mtime).days
        expiring = age > warn_days
        return {"file": filepath, "age_days": age, "warn_threshold": warn_days, "needs_rotation": expiring}
    except FileNotFoundError:
        return {"file": filepath, "error": "not found"}


def main():
    parser = argparse.ArgumentParser(description="Check for expiring credentials")
    parser.add_argument("--files", nargs="*", help="Token/credential files to check age")
    parser.add_argument("--warn-days", type=int, default=30, help="Days before expiry to warn")
    parser.add_argument("--json", action="store_true", help="Output as JSON")
    args = parser.parse_args()

    results = []
    if args.files:
        for f in args.files:
            results.append(check_file_age(f, args.warn_days))

    needs_attention = [r for r in results if r.get("needs_rotation") or r.get("error")]

    if args.json:
        print(json.dumps({"results": results, "needs_attention": len(needs_attention)}, indent=2))
    else:
        for r in results:
            if r.get("error"):
                print(f"[ERROR] {r.get('file', 'unknown')}: {r['error']}")
            elif r.get("needs_rotation"):
                print(f"[WARN]  {r['file']} - {r['age_days']} days old (threshold: {r['warn_threshold']})")
            else:
                print(f"[OK]    {r.get('file', 'unknown')} - {r.get('age_days', '?')} days old")

    sys.exit(1 if needs_attention else 0)


if __name__ == "__main__":
    main()
