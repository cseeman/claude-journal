#!/bin/bash
# Runs as dynamic context before the skill loads, so the model receives
# computed values. Config keys are documented in the README.

config="${XDG_CONFIG_HOME:-$HOME/.config}/claude-journal/config"
[ -f "$config" ] && . "$config"

backend=${JOURNAL_BACKEND:-notion}

case $backend in
  notion)
    if [ -z "$JOURNAL_DATA_SOURCE_ID" ]; then
      cat <<MSG
- NOT CONFIGURED. Create $config containing:
  JOURNAL_DATA_SOURCE_ID="<uuid of your Work Journal data source>"
  Find the uuid by fetching your journal database with the Notion MCP and
  reading the collection:// url of its data source. See the plugin README.
MSG
      exit 0
    fi
    default_colors="blue_bg green_bg yellow_bg orange_bg"
    ;;
  obsidian)
    vault=${JOURNAL_VAULT/#\~/$HOME}
    if [ -z "$vault" ] || [ ! -d "$vault" ]; then
      cat <<MSG
- NOT CONFIGURED. In $config, set JOURNAL_VAULT to the absolute path of an
  existing Obsidian vault (found '${JOURNAL_VAULT}'). See the plugin README.
MSG
      exit 0
    fi
    default_colors="info success question warning"
    ;;
  *)
    cat <<MSG
- NOT CONFIGURED. In $config, JOURNAL_BACKEND must be notion or obsidian
  (found '$backend'). See the plugin README.
MSG
    exit 0
    ;;
esac

# These lists rely on word splitting, but a * in one must stay literal.
set -f
colors=(${JOURNAL_COLORS:-$default_colors})
icons=(${JOURNAL_ICONS:-🌙 ⚔️ 🪶 ⚡ 🌸 🪐 ☀️})
set +f

if [ "${#colors[@]}" -ne 4 ] || [ "${#icons[@]}" -ne 7 ]; then
  cat <<MSG
- NOT CONFIGURED. In $config, JOURNAL_COLORS needs 4 values (found ${#colors[@]})
  and JOURNAL_ICONS needs 7 values (found ${#icons[@]}). See the plugin README.
MSG
  exit 0
fi

month=$((10#$(date +%m)))
[ "${JOURNAL_HEMISPHERE:-north}" = "south" ] && month=$(( (month + 5) % 12 + 1 ))
case $month in
  12|1|2) color=${colors[0]} ;;
  3|4|5)  color=${colors[1]} ;;
  6|7|8)  color=${colors[2]} ;;
  *)      color=${colors[3]} ;;
esac

weekday=$(( $(date +%u) - 1 ))
icon=${icons[$weekday]}

if [ "$backend" = "notion" ]; then
  echo "- Backend: notion"
  echo "- ISO date: $(date +%Y-%m-%d)"
  echo "- Month label: $(date '+%B %Y')"
  echo "- Callout icon: $icon"
  echo "- Callout color: $color"
  echo "- Data source id: $JOURNAL_DATA_SOURCE_ID"
  echo "- MCP server: ${JOURNAL_MCP_SERVER:-notion}"
  exit 0
fi

# Obsidian's Daily notes settings fill any key the config leaves unset.
settings="$vault/.obsidian/daily-notes.json"
setting() {
  [ -f "$settings" ] && sed -n "s/.*\"$1\" *: *\"\([^\"]*\)\".*/\1/p" "$settings" | head -n 1
}

# The vault stores a moment.js format, which date(1) cannot read.
moment_format=$(setting format)
if [ -z "$JOURNAL_DAILY_FORMAT" ] && [ -n "$moment_format" ] && [ "$moment_format" != "YYYY-MM-DD" ]; then
  cat <<MSG
- NOT CONFIGURED. Your vault names daily notes '$moment_format'. In $config,
  set JOURNAL_DAILY_FORMAT to the same name as a date(1) format, for example
  "%Y/%m/%Y-%m-%d". See the plugin README.
MSG
  exit 0
fi

folder=${JOURNAL_DAILY_FOLDER:-$(setting folder)}
folder=${folder%/}
note="$vault/${folder:+$folder/}$(date +"${JOURNAL_DAILY_FORMAT:-%Y-%m-%d}").md"

# Only flat ISO-named notes sort by name, so other formats report none.
previous=""
if [ -z "$JOURNAL_DAILY_FORMAT" ]; then
  today_name=$(basename "$note")
  for candidate in "$vault/${folder:+$folder/}"[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9].md; do
    [ -f "$candidate" ] && [[ $(basename "$candidate") < $today_name ]] && previous=$candidate
  done
fi

template_path() {
  [ -z "$1" ] && return
  local path="$vault/${1%.md}.md"
  [ -f "$path" ] && echo "$path" || echo "none ($path does not exist)"
}

template=$(template_path "${JOURNAL_DAILY_TEMPLATE:-$(setting template)}")
meetings_folder=${JOURNAL_MEETINGS_FOLDER:-Meetings}
meetings_folder=${meetings_folder%/}
meeting_template=$(template_path "$JOURNAL_MEETING_TEMPLATE")
one_on_one_template=$(template_path "$JOURNAL_ONE_ON_ONE_TEMPLATE")

echo "- Backend: obsidian"
echo "- ISO date: $(date +%Y-%m-%d)"
echo "- Long date: $(date '+%A, %B %-d, %Y')"
echo "- Time: $(date +%H:%M)"
echo "- Callout icon: $icon"
echo "- Callout type: $color"
echo "- Daily note: $note"
echo "- Daily note exists: $([ -f "$note" ] && echo yes || echo no)"
echo "- Previous daily note: ${previous:-none}"
echo "- Template: ${template:-none}"
echo "- Section: ${JOURNAL_SECTION:-none, append to the end of the note}"
echo "- Follow-up section: ${JOURNAL_FOLLOWUP_SECTION:-none}"
echo "- Meetings folder: $vault/$meetings_folder"
echo "- Meeting template: ${meeting_template:-none}"
echo "- 1:1 template: ${one_on_one_template:-none, use the meeting template}"
echo "- Meetings section: ${JOURNAL_MEETINGS_SECTION:-none}"
echo "- Meeting stubs: $([ "$JOURNAL_MEETING_STUBS" = yes ] && echo yes || echo no)"
