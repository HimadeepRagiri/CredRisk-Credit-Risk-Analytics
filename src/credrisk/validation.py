"""Lightweight local validation for the selected Home Credit CSV files."""

from __future__ import annotations

from pathlib import Path
from typing import Any

import pandas as pd

from .data_contract import REQUIRED_FILES


def inspect_csv(path: Path, required_columns: set[str]) -> dict[str, Any]:
    """Read a CSV header and a few key columns to validate its shape and keys."""
    if not path.exists():
        return {"file": path.name, "exists": False, "error": "File not found"}

    header = pd.read_csv(path, nrows=0).columns.tolist()
    missing = sorted(required_columns.difference(header))
    result: dict[str, Any] = {
        "file": path.name,
        "exists": True,
        "column_count": len(header),
        "missing_required_columns": missing,
    }

    if missing:
        result["valid_header"] = False
        return result

    usecols = [c for c in ["SK_ID_CURR", "SK_ID_BUREAU", "SK_ID_PREV", "TARGET"] if c in header]
    sample = pd.read_csv(path, usecols=usecols, nrows=100_000)
    result["sample_rows_read"] = int(len(sample))
    result["valid_header"] = True

    key = "SK_ID_CURR" if "SK_ID_CURR" in sample.columns else None
    if key:
        result["sample_null_applicant_ids"] = int(sample[key].isna().sum())

    if "TARGET" in sample.columns:
        target = pd.to_numeric(sample["TARGET"], errors="coerce")
        result["sample_target_values"] = sorted(target.dropna().unique().tolist())
        result["sample_default_rate_2y"] = float(target.mean()) if target.notna().any() else None

    return result


def validate_dataset(data_dir: str | Path) -> list[dict[str, Any]]:
    root = Path(data_dir)
    return [inspect_csv(root / name, required) for name, required in REQUIRED_FILES.items()]


def validate_application_frame(frame: pd.DataFrame) -> list[str]:
    """Return validation errors; an empty list means the checks passed."""
    errors: list[str] = []
    required = REQUIRED_FILES["application_train.csv"]
    missing = required.difference(frame.columns)
    if missing:
        return [f"Missing columns: {sorted(missing)}"]

    if frame["SK_ID_CURR"].isna().any():
        errors.append("SK_ID_CURR contains null values")
    if frame["SK_ID_CURR"].duplicated().any():
        errors.append("SK_ID_CURR is not unique in application_train")

    target = pd.to_numeric(frame["TARGET"], errors="coerce")
    invalid_targets = set(target.dropna().unique()) - {0, 1}
    if target.isna().any() or invalid_targets:
        errors.append("TARGET must contain only non-null values 0 or 1")

    for column in ["AMT_INCOME_TOTAL", "AMT_CREDIT", "AMT_ANNUITY"]:
        values = pd.to_numeric(frame[column], errors="coerce")
        if (values.dropna() < 0).any():
            errors.append(f"{column} contains negative values")

    return errors
