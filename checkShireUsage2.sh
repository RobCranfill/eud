#!/usr/bin/env bash
# checkShireUsage.sh - fetch yesterday's electric usage and email it once per day.
# Meant to be run by cron several times a day (e.g. 33 12-16 * * *).
# After the first success for a given date it exits quietly, so later runs are no-ops.

set -u

echo "$0 running at `date`"

# Cron starts in $HOME with a bare PATH, so work from the script's own directory.
cd "$(dirname "$0")"/eud || exit 1

MAIL="/home/rob/.local/bin/cransend2.sh"
EMAIL_TO="robcranfill@gmail.com"   # <-- set this
DEBUG=""                     # e.g. "--debug", or leave empty

REPORT_DATE=$(date -d yesterday +%F)
STATE_DIR="$HOME/.local/state/eud"
DONE_FILE="$STATE_DIR/done-$REPORT_DATE"

mkdir -p "$STATE_DIR"

# Already reported for this date? Nothing to do.
[ -e "$DONE_FILE" ] && exit 0

# Tidy up old markers.
find "$STATE_DIR" -name 'done-*' -mtime +14 -delete

CSV_TEMP_FILE=$(mktemp /tmp/eud-XXXXXX.csv)
trap 'rm -f "$CSV_TEMP_FILE"' EXIT

# Log a failure and quit. Earlier attempts log a warning; the last
# scheduled attempt of the day (16:xx or later) logs an error.
fail() {
  local prio=user.warning
  [ "$(date +%-H)" -ge 16 ] && prio=user.err
  logger -s -t eud -p "$prio" "$1"
  exit 1
}

# $DEBUG is intentionally unquoted so an empty value passes no argument.
# shellcheck disable=SC2086
if ! ./electric-usage-downloader-rpi $DEBUG \
     --config config.yaml \
     --start "$REPORT_DATE" --end "$REPORT_DATE" \
     --csv-file "$CSV_TEMP_FILE"; then
  fail "$0: downloader failed for $REPORT_DATE (data not ready / partial day?)"
fi

if ! TOTAL=$(python3 read_days_total.py "$CSV_TEMP_FILE"); then
  fail "$0: could not parse CSV for $REPORT_DATE"
fi

SUBJ="Power usage on $REPORT_DATE"

HTML=$(
  {
    printf '<html><body>\n'
    printf '<h3>%s</h3>\n' "$SUBJ"
    printf '<p><b>Total power used: %s</b></p>\n' "$TOTAL"
    printf '</body></html>\n'
  }
)


if printf '%s' "$HTML" | "$MAIL" -s "$SUBJ" "$EMAIL_TO"; then
  touch "$DONE_FILE"   # success: later runs today will exit immediately
  logger -s -t eud "eud Email sent OK"
else
  fail "$0: sending email failed for $REPORT_DATE"
fi
