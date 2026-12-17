from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

from credrisk.validation import validate_dataset  # noqa: E402


def main() -> int:
    parser = argparse.ArgumentParser(description="Validate selected Home Credit files.")
    parser.add_argument("--data-dir", default="data/source/home_credit", help="Folder containing the three required CSV files")
    args = parser.parse_args()

    results = validate_dataset(args.data_dir)
    print(json.dumps(results, indent=2))
    failed = [r for r in results if not r.get("exists") or not r.get("valid_header", False)]
    if failed:
        print("\nVALIDATION FAILED: resolve missing files/columns before uploading to Fabric.")
        return 1
    print("\nHEADER VALIDATION PASSED. This is an initial structural check, not a full data-quality audit.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
