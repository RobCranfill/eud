#!/usr/bin/env python3
"""Read the CSV written by electric-usage-downloader (--csv-file).

Columns: StartUnixMillis, EndUnixMillis, WattHours, CostInCents, MeterName
(MeterName is only filled in when there are multiple meters.)

Usage:
    python3 read_days_total.py usage_data.csv
"""
import argparse
import csv
from collections import defaultdict
from datetime import datetime
from zoneinfo import ZoneInfo


def read_rows(path, tz):
    rows = []
    with open(path, newline="") as f:
        for rec in csv.reader(f):
            if not rec or not rec[0].strip():
                continue
            try:
                start_ms = int(rec[0])
            except ValueError:
                continue  # header row or junk line
            rows.append(
                {
                    "start": datetime.fromtimestamp(start_ms / 1000, tz),
                    "end": datetime.fromtimestamp(int(rec[1]) / 1000, tz),
                    "wh": float(rec[2]) if rec[2] else 0.0,
                    "cents": float(rec[3]) if rec[3] else 0.0,
                    "meter": rec[4] if len(rec) > 4 else "",
                }
            )
    return rows


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("csv_file")
    ap.add_argument("--tz", default="America/Los_Angeles",
                    help="timezone for displaying timestamps")
    args = ap.parse_args()

    rows = read_rows(args.csv_file, ZoneInfo(args.tz))
    if not rows:
        print("No data rows found.")
        return

    total_wh = sum(r["wh"] for r in rows)
    print(f"{total_wh / 1000:.2f} kWh")


if __name__ == "__main__":
    main()
