# claude-journal

A Claude Code plugin that appends a short, glanceable summary of the current session to a work journal in Notion or an Obsidian vault. Run `/journal:journal` between working sessions and move on.

Each entry is one callout per topic: a bold headline stating the outcome, a metadata line linking every ticket, PR, and branch touched, and up to four one-sentence facts. Follow-ups get their own `Next:` or `Open:` bullet so tomorrow's scan finds them.

The callout color follows the season and the icon follows the weekday, so a month of entries reads as a calendar at a glance. The daily page gets the same weekday icon, so the database view shows it too.

| Season | Color  |   | Weekday   | Icon |
|--------|--------|---|-----------|------|
| Winter | blue   |   | Monday    | 🌙   |
| Spring | green  |   | Tuesday   | ⚔️   |
| Summer | yellow |   | Wednesday | 🪶   |
| Autumn | orange |   | Thursday  | ⚡   |
|        |        |   | Friday    | 🌸   |
|        |        |   | Saturday  | 🪐   |
|        |        |   | Sunday    | ☀️   |

## Example entry

```
**Opened PR 4 of the PROJ-7003 stack; all ACs closed except CI**
PROJ-7003 · PR 5670 · `proj-7003-import-selection`
- Rebased all four branches onto develop with no conflicts.
- PR 4 adds the import selection scope and a spec-level ledger fold.
- Next: watch CI on PR 5670.
```

## Requirements

- Claude Code.
- The Notion MCP server, added under the alias `notion`:

  ```
  claude mcp add --transport http notion https://mcp.notion.com/mcp
  ```

  A different alias works too. Set `JOURNAL_MCP_SERVER` in the config file to its name. Claude may then ask permission for the Notion tools on first use, because the skills pre-approve only the aliases `notion` and `notion_personal`; allow them once or add them to your permission rules.

## Setup

1. Install the plugin.

   ```
   /plugin marketplace add cseeman/claude-journal
   /plugin install journal@cseeman
   ```

2. Create a Notion database for the journal with these properties:

   | Property   | Type         | Notes                              |
   |------------|--------------|------------------------------------|
   | Name       | Title        | Daily pages are titled `YYYY-MM-DD` |
   | Tags       | Multi-select | Options `Work`, `Daily`, `Monthly`  |
   | Start Date | Date         | Set to the entry's date             |

3. Find the database's data source id. Ask Claude to fetch the database URL with the Notion MCP; the response contains a `collection://<uuid>` line. The uuid is the id.

4. Write the config file at `~/.config/claude-journal/config`:

   ```sh
   JOURNAL_DATA_SOURCE_ID="<uuid>"
   ```

5. Run `/journal:journal` at the end of a session. The first run in a month also creates a monthly index page with a filtered view of that month's daily pages.

## Obsidian

Set the backend and vault in the config file instead of a data source id. No MCP server is needed; the skills edit the vault's Markdown files directly.

```sh
JOURNAL_BACKEND="obsidian"
JOURNAL_VAULT="$HOME/Documents/Obsidian Vault"
```

The daily note's folder, name, and template come from the vault's Daily notes settings (`.obsidian/daily-notes.json`). These optional keys override them:

```sh
JOURNAL_DAILY_FOLDER="Journal/Daily"     # folder inside the vault
JOURNAL_DAILY_FORMAT="%Y/%m/%Y-%m-%d"    # note name as a date(1) format
JOURNAL_DAILY_TEMPLATE="Templates/Daily" # template note, .md optional
JOURNAL_SECTION="## Log"                 # heading to write under; default is the end of the note
JOURNAL_FOLLOWUP_SECTION="## Follow-ups" # heading for follow-up checkboxes; default keeps them in the callout
JOURNAL_MEETINGS_FOLDER="Meetings"        # folder for meeting notes; this is the default
JOURNAL_MEETING_TEMPLATE="Templates/Meeting"   # template for a new meeting note
JOURNAL_ONE_ON_ONE_TEMPLATE="Templates/1-1"    # template for a 1:1; default is the meeting template
JOURNAL_MEETINGS_SECTION="## Meetings"   # heading in the daily note that links each meeting note
JOURNAL_MEETING_STUBS="yes"              # start-day creates a note for each of today's calendar meetings
```

With `JOURNAL_FOLLOWUP_SECTION` set, each actionable `Next:` becomes a `- [ ]` checkbox under that heading, so you can tick it off and search for it. `Open:` questions stay in the callout. The skill never ticks or removes a checkbox.

A daily template that fits these settings:

```
---
date: {{date}}
tags: [daily]
---
# {{date:dddd, MMMM D, YYYY}}

## Focus

## Meetings

## Log

## Follow-ups
```

Leave out placeholder bullets; the skill writes into an empty section and adds a missing heading itself.

The vault stores its name format in moment.js syntax, which the plugin cannot translate. If it is anything other than `YYYY-MM-DD`, the skill stops and asks for `JOURNAL_DAILY_FORMAT`.

Entries are callouts. The type follows the season and the weekday icon leads the headline:

```
> [!info] 🌙 Opened PR 4 of the PROJ-7003 stack; all ACs closed except CI
> PROJ-7003 · PR 5670 · `proj-7003-import-selection`
> - Rebased all four branches onto develop with no conflicts.
> - Next: watch CI on PR 5670.
```

The default types `info success question warning` render blue, green, yellow, and orange in the default theme. `JOURNAL_COLORS` takes any four callout types, including custom ones from a CSS snippet.

A new daily note is built from the template, filling `{{date}}`, `{{title}}`, `{{time}}`, and `{{date:FORMAT}}`. Without a template it gets `date` and `tags: [work, daily]` frontmatter. There is no monthly index page in Obsidian; a Bases or Dataview query over the daily folder does that job.

The skills pre-approve Read, Write, and Edit so a run does not prompt. Their instructions limit writes to today's daily note and new meeting notes.

A meeting note is named `<date> <meeting name>` in the meetings folder and built from the meeting template, or the 1:1 template for a meeting with one other person. An existing meeting note is never changed. With `JOURNAL_MEETINGS_SECTION` set, the daily note links each one in time order: `- 13:30 [[2026-12-18 Christine & Colin 1-1]]`.

## Customizing

All customization goes in the config file, so plugin updates never overwrite it.

```sh
JOURNAL_MCP_SERVER="notion_personal"                    # if your Notion server is not aliased notion
JOURNAL_HEMISPHERE="south"                             # shifts the seasons by six months
JOURNAL_COLORS="blue_bg green_bg yellow_bg orange_bg"  # winter spring summer autumn (Obsidian: callout types)
JOURNAL_ICONS="🌙 ⚔️ 🪶 ⚡ 🌸 🪐 ☀️"                    # Monday through Sunday
```

`JOURNAL_COLORS` needs exactly four values and `JOURNAL_ICONS` exactly seven; anything else stops the skill with a message naming the count.

Notion colors are callout backgrounds: `gray_bg`, `brown_bg`, `orange_bg`, `yellow_bg`, `green_bg`, `blue_bg`, `purple_bg`, `pink_bg`, `red_bg`.

## Usage

- `/journal:journal` composes the entry from the session.
- `/journal:journal <text>` uses your text as the bullets and still composes the headline and metadata line.
- `/journal:meeting <name> [HH:MM] [with <names>]` creates a meeting note and links it from today's note (Obsidian only).
- `/journal:start-day` creates today's page with its properties set and nothing in the body, ready for your own notes. If the page exists, it fixes wrong `Tags` or `Start Date` and leaves the body alone. In Obsidian it creates today's note from the template and leaves an existing note's text untouched. With `JOURNAL_MEETING_STUBS="yes"` and a calendar connector (Microsoft 365), it also creates a meeting note for each of today's meetings and links it, skipping all-day, cancelled, declined and free events and events with no one else invited. Run it again after a calendar change to add the new ones. Its report also lists the unchecked follow-ups left in the previous daily note, without copying them.

## How it works

`today.sh` runs before the skill loads and injects the date, month label, icon, color, and data source id (or, for Obsidian, the daily note path and template), so the model never computes any of them. The skill then makes three Notion calls on a normal day: an exact-title lookup, a fetch of today's page, and an append. The first run of a day instead fetches the monthly page, to retry its view if creating it failed, then creates the daily page and fetches it to verify.

The skill follows the Agent Skills open standard, but the dynamic-context injection and pre-approved tools are Claude Code features. To use the SKILL.md with another tool, run `today.sh` yourself and paste its output in place of the Today block.

## Tests

```
bash test/today_test.sh
```

## License

MIT
