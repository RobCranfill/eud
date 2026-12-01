#!/bin/bash
# Check the SeaShire's power usage and send an email.
# Send this script's output to /dev/null; it should log anything it needs to say.

MAIL="/home/rob/.local/bin/cransend2.sh"
EMAIL_TO="robcranfill@gmail.com"
CSV_TEMP_FILE="/tmp/eud_usage.csv"

# if you want output from the downloader:
# DEBUG='--debug'

cd /home/rob/.local/bin/eud


# Date for data - yesterday takes a while to show up.
REPORT_DATE="$(date -d yesterday +%F)"

# Safest, but kinda late:
# REPORT_DATE="$(date -d '2 days ago' +%F)"

# FOR TESTING, FORCE A PARTICULAR DAY
# if you use today's date, you will force a 'partial day' failure.
#
# REPORT_DATE='2026-11-30'


# use built go app:
if ! ./electric-usage-downloader-rpi $DEBUG \
  --config config.yaml \
  --start "$REPORT_DATE" --end "$REPORT_DATE" \
  --csv-file "$CSV_TEMP_FILE"; then
  FAILED=1
  MESSAGE2="$0 failed! partial day?"
elif ! MESSAGE2=$(python3 read_days_total.py "$CSV_TEMP_FILE"); then
  FAILED=1
  MESSAGE2="$0: couldn't parse $CSV_TEMP_FILE"
else
  FAILED=0
fi
rm -f "$CSV_TEMP_FILE"

if [ "$FAILED" = 1 ]; then
  logger -s -t eud -p user.err "$MESSAGE2"
fi


SUBJ="SeaShire power usage $REPORT_DATE"

HTML=$(
  {
    # printf 'To: %s\n' "$EMAIL_TO"
    # printf 'Subject: %s\n' "$SUBJ"
    # printf 'MIME-Version: 1.0\n'
    # printf 'Content-Type: text/html; charset=UTF-8\n'
    # printf '\n'
    printf '<html><body>\n'
    printf '<h3>%s</h3>\n'  "$SUBJ"
    printf '<p>%s %s</p>\n' "$MESSAGE1" "$MESSAGE2"
    printf '</body></html>\n'
  }
)

# printf '%s\n' "$HTML"

printf '%s' "$HTML" | "$MAIL" -s "$SUBJ" "$EMAIL_TO"
