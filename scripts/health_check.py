#!/usr/bin/env python3
"""
Multi-endpoint health checker with configurable thresholds.
Useful for preflight checks before deployments or maintenance windows.
"""
import argparse
import json
import sys
import time
import urllib.request
import urllib.error


def check_endpoint(url, timeout=5):
    start = time.time()
    try:
        req = urllib.request.Request(url, method='GET')
        with urllib.request.urlopen(req, timeout=timeout) as resp:
            elapsed = round((time.time() - start) * 1000)
            return {"url": url, "status": resp.status, "latency_ms": elapsed, "healthy": resp.status < 400}
    except urllib.error.HTTPError as e:
        elapsed = round((time.time() - start) * 1000)
        return {"url": url, "status": e.code, "latency_ms": elapsed, "healthy": False}
    except Exception as e:
        elapsed = round((time.time() - start) * 1000)
        return {"url": url, "status": 0, "latency_ms": elapsed, "healthy": False, "error": str(e)}


def main():
    parser = argparse.ArgumentParser(description="Health check multiple endpoints")
    parser.add_argument("endpoints", nargs="+", help="URLs to check")
    parser.add_argument("--timeout", type=int, default=5, help="Timeout per request in seconds")
    parser.add_argument("--json", action="store_true", help="Output as JSON")
    args = parser.parse_args()

    results = [check_endpoint(url, args.timeout) for url in args.endpoints]
    all_healthy = all(r["healthy"] for r in results)

    if args.json:
        print(json.dumps({"healthy": all_healthy, "results": results}, indent=2))
    else:
        for r in results:
            status = "OK" if r["healthy"] else "FAIL"
            print(f"[{status}] {r['url']} - HTTP {r['status']} ({r['latency_ms']}ms)")
        print(f"\nOverall: {'HEALTHY' if all_healthy else 'UNHEALTHY'}")

    sys.exit(0 if all_healthy else 1)


if __name__ == "__main__":
    main()
