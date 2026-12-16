# Obsidian backend

Read this only when the Today block says `Backend: obsidian`. Every value named below ("Daily note", "Template", "Section", and the rest) comes from the Today block. Work only with the Read, Edit, and Write tools; never touch any file but the daily note.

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

If "Daily note exists" is `yes`, report "already started" with the path and change nothing. Otherwise `Write` the body from "Create the daily note" and report the path.

<hard-rules>
  <rule>IMPORTANT: Never rewrite, reorder, or reformat existing lines of the note. Only insert, apart from replacing an empty placeholder bullet.</rule>
  <rule>Never create a second note for a date that already has one.</rule>
  <rule>Never tick, untick, or remove an existing checkbox.</rule>
</hard-rules>
