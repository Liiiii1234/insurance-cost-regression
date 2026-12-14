"""Prepare the insurance CSV from KaggleHub or a downloaded ZIP."""

import argparse
import csv
from io import StringIO
from pathlib import Path
from zipfile import BadZipFile, ZipFile


DATASET = "mirichoi0218/insurance/versions/1"
DEST = Path(__file__).resolve().parent / "Dataset3_Insurance.csv"
COLUMNS = ["age", "sex", "bmi", "children", "smoker", "region", "charges"]


def validate(data):
    reader = csv.DictReader(StringIO(data.decode("utf-8-sig")))
    if reader.fieldnames != COLUMNS or sum(1 for _ in reader) != 1338:
        raise ValueError("Expected the seven insurance columns and 1,338 rows.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--archive", type=Path, help="Use a local Kaggle ZIP.")
    args = parser.parse_args()

    if DEST.exists():
        validate(DEST.read_bytes())
        print(f"Dataset already present: {DEST}. Leaving it unchanged.")
        return

    if args.archive:
        with ZipFile(args.archive) as archive:
            data = archive.read("insurance.csv")
    else:
        try:
            import kagglehub
        except ImportError as exc:
            raise SystemExit(
                "Run python -m pip install kagglehub or supply --archive PATH."
            ) from exc
        folder = Path(kagglehub.dataset_download(DATASET))
        data = (folder / "insurance.csv").read_bytes()

    validate(data)
    with DEST.open("xb") as output:
        output.write(data)
    print(f"Prepared {DEST} (1,338 rows).")


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, BadZipFile, KeyError) as exc:
        raise SystemExit(f"Dataset setup failed: {exc}") from exc
