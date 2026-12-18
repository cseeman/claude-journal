---
name: meeting
description: Create a meeting note in my Obsidian vault from the meeting template and link it from today's daily note. Use when a meeting starts or to take notes for one. Not for logging session work (use /journal:journal).
argument-hint: "<meeting name> [HH:MM] [with <names>]"
disable-model-invocation: true
allowed-tools: Read, Write, Edit
---

## Today

!`"${CLAUDE_SKILL_DIR}/../journal/today.sh"`

Do not infer any of these values from memory. If the block above says NOT CONFIGURED, show its instructions to the user and stop. If it says `Backend: notion`, say that meeting notes need the Obsidian backend and stop.

## Steps

**1. Read the arguments:** `$ARGUMENTS`. If they are empty, ask for the meeting name and stop.
- A trailing `with <names>` lists the attendees, separated by commas or "and".
- A time such as `13:30`, `1:30pm` or `9am` just before that (or at the end) is the start time, as `HH:MM`. Without one, use the Time from the Today block.
- What is left is the meeting name, kept as written.
- It is a 1:1 when the name contains `1:1`, `1-1` or `1on1`, or when exactly one attendee is named.

**2. Create and link it:** read `${CLAUDE_SKILL_DIR}/../journal/obsidian.md` and follow its "Meeting note" section.

**3. Report** the meeting note's path, whether it was new or already there, and whether the daily note got a link.
