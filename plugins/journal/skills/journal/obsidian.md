# Obsidian backend

Read this only when the Today block says `Backend: obsidian`. Every value named below ("Daily note", "Template", "Section", and the rest) comes from the Today block. Work only with the Read, Edit, and Write tools; never touch any file but the daily note and, under "Meeting note", the meeting's own note.

## Create the daily note

Only when "Daily note exists" is `no`.

- **Template is a path:** Read it and fill Obsidian's core template variables: `{{date}}` and `{{title}}` become the ISO date, `{{time}}` becomes the Time, and `{{date:FORMAT}}` becomes the date rendered in that moment.js format (for example `dddd, MMMM D, YYYY` is the Long date). Leave any other `{{...}}` or `<% ... %>` text as written and mention it in the report.
- **Template is none:** use this body:
  ```
  ---
  date: <ISO date>
  tags: [work, daily]
  ---
  ```

Never edit the template file itself.

## Meeting note

Takes a meeting name, a start time (`HH:MM`, 24-hour), whether it is a 1:1, and optionally the attendees' names.

1. **Name it** `<ISO date> <meeting name>`, with each of `/ \ : * ? " < > | # ^ [ ]` replaced by `-`. The note is `<Meetings folder>/<name>.md`.
2. **Create it** only if that file does not exist; never change an existing meeting note.
   - Template: the 1:1 template for a 1:1 when it is a path, otherwise the Meeting template. Fill the variables as in "Create the daily note", except `{{title}}` becomes the note's name and `{{time}}` the start time.
   - Template is none: use frontmatter `date`, `time`, `tags: [meeting]` and `attendees`, then `# <meeting name>`.
   - With attendees: set the frontmatter `attendees:` to a YAML list of their names, leaving out the user. For a 1:1, also set `with:` to the other person's name when the frontmatter has that key.
   - Never copy the event's description or body: it holds join links and passcodes.
3. **Link it** from the daily note, only when "Meetings section" is a heading and that section has no `[[<name>]]` yet. Create the daily note first if it does not exist. The link is `- <HH:MM> [[<name>]]`, placed in the Meetings section before the first link with a later time, or at the end of the section. If the heading is missing, add it directly above "Section" when that heading exists, otherwise at the end of the note.

## Journal

**1. Read the daily note** if it exists, once. Otherwise build its body with "Create the daily note".

**2. Compose the entry** with the same rules, argument handling, and limits as the Notion entry in SKILL.md, in this shape:

```
> [!<callout type>] <callout icon> <headline: the outcome, past tense, under 12 words>
> [PROJ-1234](url) · [PR 5678](url) · `branch-name`
> - <fact, one sentence, starts with a verb>
> - Next: <follow-up> / Open: <question, and who owes the answer>
```

Two topics are two callouts with one blank line between them. Skip a `Next:` or `Open:` bullet already in today's note unless its status changed. Skip the Notion auto-link backtick rule; Obsidian does not auto-link.

**3. Split out follow-ups**, only when "Follow-up section" is a heading. Each `Next:` that the user can act on and tick off becomes a `- [ ] <action, starts with a verb>` checkbox instead of a callout bullet. An `Open:` question stays in the callout. Skip a checkbox whose action already appears unchecked anywhere in today's note.

**4. Place the entry.** The callout goes in "Section" and any checkboxes go in "Follow-up section", each by the same rule:
- `none`: after the last line of the note.
- A heading: at the end of that section, which runs until the next heading of the same or higher level or the end of the note. If the section holds only an empty placeholder bullet (`- ` or `- [ ] `), replace that bullet. If the heading is missing, add it at the end of the note.

Keep exactly one blank line before and after each callout, so it never joins a list above or below it. Checkboxes join the existing list in their section.

**5. Write.** Existing note: one `Edit` per insertion point, each changing only that point. New note: one `Write` of the full body with everything placed. A successful call is the verification.

**6. Confirm.** Report the headline(s) and any follow-ups written, and the note path.

## Start day

**1. The daily note.** If "Daily note exists" is `no`, `Write` the body from "Create the daily note". An existing note keeps its text.

**2. Meeting stubs,** only when "Meeting stubs" is `yes` and "Meetings section" is a heading. Running again later adds only what is missing.
- List today's events with the calendar tool in this session, for example Microsoft 365 `outlook_calendar_search` with query `*`, today 00:00 to tomorrow 00:00, order `oldest`, following `nextOffset`. With no calendar tool, skip this step and say so. If the call fails, report the error and keep the daily note.
- Skip all-day, cancelled and declined events, events shown as free, and events with no attendee besides the user.
- For each other event, follow "Meeting note": the subject is the name, the start time as the calendar gives it, the attendees' display names, and a 1:1 when exactly one other person attends.

**3. Report** whether the note was created or already started, its path, and each meeting note as created, already there, or skipped with the reason. When "Previous daily note" is a path, read it and list its unchecked checkboxes that have text, so nothing open is forgotten. Only report them; never copy them into today's note.

<hard-rules>
  <rule>IMPORTANT: Never rewrite, reorder, or reformat existing lines of the note. Only insert, apart from replacing an empty placeholder bullet.</rule>
  <rule>Never create a second note for a date that already has one.</rule>
  <rule>Never tick, untick, or remove an existing checkbox.</rule>
</hard-rules>
