"""Evaluate the production release manifest and emit a structured decision."""
import json
from pathlib import Path
import subprocess
import sys

def main():
    if len(sys.argv) != 2:
        print("Usage: python3 policy/gate.py MANIFEST.json", file=sys.stderr)
        return 2
    policy = Path(__file__).resolve().with_name("release.rego")
    try:
        result = subprocess.run(["opa", "eval", "--format", "json", "--data", str(policy),
                                 "--input", sys.argv[1], "data.release.decision"],
                                capture_output=True, text=True, timeout=15, check=True)
        decision = json.loads(result.stdout)["result"][0]["expressions"][0]["value"]
        if not isinstance(decision["allow"], bool):
            raise ValueError("Expected a boolean decision.")
    except (OSError, subprocess.SubprocessError, ValueError, KeyError, IndexError, TypeError) as exc:
        print(f"Policy unavailable or invalid manifest: {exc}", file=sys.stderr)
        return 2
    print(json.dumps(decision, indent=2, sort_keys=True))
    return 0 if decision["allow"] else 1

if __name__ == "__main__":
    sys.exit(main())
