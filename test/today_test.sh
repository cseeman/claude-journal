#!/bin/bash
# Usage: bash test/today_test.sh [path/to/today.sh]
script="${1:-$(cd "$(dirname "$0")/.." && pwd)/plugins/journal/skills/journal/today.sh}"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/empty" "$tmp/config/claude-journal" "$tmp/cwd"
touch "$tmp/cwd/a" "$tmp/cwd/b"
echo 'JOURNAL_DATA_SOURCE_ID="test-id"' > "$tmp/config/claude-journal/config"

cat > "$tmp/bin/date" <<'STUB'
#!/bin/bash
case "$1" in
  +%m) echo "$FAKE_MONTH" ;;
  +%u) echo "$FAKE_WEEKDAY" ;;
  +%Y-%m-%d) echo "2026-$FAKE_MONTH-15" ;;
  +%Y/%m/%Y-%m-%d) echo "2026/$FAKE_MONTH/2026-$FAKE_MONTH-15" ;;
  *) echo "Fake 2026" ;;
esac
STUB
chmod +x "$tmp/bin/date"

failures=0

run() {
  (cd "$tmp/cwd" && env -i PATH="$tmp/bin:$PATH" XDG_CONFIG_HOME="$tmp/config" \
    FAKE_MONTH=01 FAKE_WEEKDAY=1 "$@" bash "$script")
}

expect() {
  local name=$1 want=$2 got=$3
  if [[ "$got" == *"$want"* ]]; then
    echo "ok   $name"
  else
    echo "FAIL $name: wanted '$want' in: $got"
    failures=$((failures + 1))
  fi
}

season() { expect "$1" "Callout color: $2" "$(run FAKE_MONTH="$3" JOURNAL_HEMISPHERE="$4")"; }

season "north january is winter" blue_bg 01 north
season "north march is spring" green_bg 03 north
season "north august is summer, leading zero" yellow_bg 08 north
season "north september is autumn, leading zero" orange_bg 09 north
season "north december is winter" blue_bg 12 north
season "south january is summer" yellow_bg 01 south
season "south march is autumn" orange_bg 03 south
season "south june is winter" blue_bg 06 south
season "south september is spring" green_bg 09 south

expect "monday icon" "Callout icon: 🌙" "$(run FAKE_WEEKDAY=1)"
expect "sunday icon" "Callout icon: ☀️" "$(run FAKE_WEEKDAY=7)"
expect "iso date" "ISO date: 2026-08-15" "$(run FAKE_MONTH=08)"
expect "data source id" "Data source id: test-id" "$(run)"
expect "default server" "MCP server: notion" "$(run)"
expect "custom server" "MCP server: notion_personal" "$(run JOURNAL_MCP_SERVER=notion_personal)"

expect "missing config" "NOT CONFIGURED" "$(run XDG_CONFIG_HOME="$tmp/empty")"
expect "too few colors" "JOURNAL_COLORS needs 4 values (found 1)" "$(run JOURNAL_COLORS=red_bg)"
expect "too few icons" "JOURNAL_ICONS needs 7 values (found 2)" "$(run JOURNAL_ICONS="x y")"
expect "glob stays literal" "Callout icon: *" "$(run JOURNAL_ICONS="* * * * * * *")"

vault="$tmp/vault"
mkdir -p "$vault/.obsidian" "$vault/Daily" "$vault/Templates"
touch "$vault/Templates/Daily.md" "$vault/Daily/2026-02-15.md"
cat > "$vault/.obsidian/daily-notes.json" <<'JSON'
{
  "folder": "Daily",
  "format": "YYYY-MM-DD",
  "template": "Templates/Daily"
}
JSON
bare="$tmp/bare"
mkdir -p "$bare"
obsidian() { run JOURNAL_BACKEND=obsidian JOURNAL_VAULT="$vault" "$@"; }

expect "obsidian backend" "Backend: obsidian" "$(obsidian)"
expect "obsidian winter callout" "Callout type: info" "$(obsidian)"
expect "obsidian summer callout" "Callout type: question" "$(obsidian FAKE_MONTH=07)"
expect "obsidian note from settings" "Daily note: $vault/Daily/2026-01-15.md" "$(obsidian)"
expect "obsidian note missing" "Daily note exists: no" "$(obsidian)"
expect "obsidian note exists" "Daily note exists: yes" "$(obsidian FAKE_MONTH=02)"
expect "obsidian template from settings" "Template: $vault/Templates/Daily.md" "$(obsidian)"
expect "obsidian folder override" "Daily note: $vault/Journal/2026-01-15.md" "$(obsidian JOURNAL_DAILY_FOLDER=Journal/)"
expect "obsidian template missing" "Template: none ($vault/Nope.md does not exist)" "$(obsidian JOURNAL_DAILY_TEMPLATE=Nope)"
expect "obsidian no settings" "Daily note: $bare/2026-01-15.md" "$(run JOURNAL_BACKEND=obsidian JOURNAL_VAULT="$bare")"
expect "obsidian no settings template" "Template: none" "$(run JOURNAL_BACKEND=obsidian JOURNAL_VAULT="$bare")"
expect "obsidian default section" "Section: none, append to the end of the note" "$(obsidian)"
expect "obsidian section" "Section: ## Log" "$(obsidian JOURNAL_SECTION="## Log")"
expect "obsidian default follow-up section" "Follow-up section: none" "$(obsidian)"
expect "obsidian follow-up section" "Follow-up section: ## Follow-ups" "$(obsidian JOURNAL_FOLLOWUP_SECTION="## Follow-ups")"
touch "$vault/Templates/Meeting.md" "$vault/Templates/1-1.md"
expect "obsidian default meetings folder" "Meetings folder: $vault/Meetings" "$(obsidian)"
expect "obsidian meetings folder override" "Meetings folder: $vault/Work/Meetings" "$(obsidian JOURNAL_MEETINGS_FOLDER=Work/Meetings/)"
expect "obsidian default meeting template" "Meeting template: none" "$(obsidian)"
expect "obsidian meeting template" "Meeting template: $vault/Templates/Meeting.md" "$(obsidian JOURNAL_MEETING_TEMPLATE=Templates/Meeting)"
expect "obsidian meeting template missing" "Meeting template: none ($vault/Nope.md does not exist)" "$(obsidian JOURNAL_MEETING_TEMPLATE=Nope)"
expect "obsidian default 1:1 template" "1:1 template: none, use the meeting template" "$(obsidian)"
expect "obsidian 1:1 template" "1:1 template: $vault/Templates/1-1.md" "$(obsidian JOURNAL_ONE_ON_ONE_TEMPLATE=Templates/1-1.md)"
expect "obsidian default meetings section" "Meetings section: none" "$(obsidian)"
expect "obsidian meetings section" "Meetings section: ## Meetings" "$(obsidian JOURNAL_MEETINGS_SECTION="## Meetings")"
expect "obsidian meeting stubs off by default" "Meeting stubs: no" "$(obsidian)"
expect "obsidian meeting stubs" "Meeting stubs: yes" "$(obsidian JOURNAL_MEETING_STUBS=yes)"
touch "$vault/Daily/2025-12-31.md" "$vault/Daily/2026-01-14.md" "$vault/Daily/2026-01-16.md" "$vault/Daily/notes.md"
expect "obsidian previous daily note" "Previous daily note: $vault/Daily/2026-01-14.md" "$(obsidian)"
expect "obsidian no previous daily note" "Previous daily note: none" "$(run JOURNAL_BACKEND=obsidian JOURNAL_VAULT="$bare")"
expect "obsidian previous needs iso names" "Previous daily note: none" "$(obsidian JOURNAL_DAILY_FORMAT=%Y/%m/%Y-%m-%d)"
expect "obsidian missing vault" "set JOURNAL_VAULT" "$(run JOURNAL_BACKEND=obsidian JOURNAL_VAULT="$tmp/nope")"
expect "unknown backend" "(found 'evernote')" "$(run JOURNAL_BACKEND=evernote)"

sed -i '' 's/YYYY-MM-DD/YYYY\/MM\/YYYY-MM-DD/' "$vault/.obsidian/daily-notes.json"
expect "obsidian moment format needs override" "names daily notes 'YYYY/MM/YYYY-MM-DD'" "$(obsidian)"
expect "obsidian format override" "Daily note: $vault/Daily/2026/01/2026-01-15.md" "$(obsidian JOURNAL_DAILY_FORMAT=%Y/%m/%Y-%m-%d)"

if [ "$failures" -ne 0 ]; then
  echo "$failures failed"
  exit 1
fi
echo "all passed"
