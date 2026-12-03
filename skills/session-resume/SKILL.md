---
name: session-resume
description: Use at the start of a new conversation when the user pastes a session handoff, or says "/session-resume", "resume", "pick up where we left off", "continue from the handoff", "what were we working on". Takes the pasted handoff, checks every claim in it against live sources, reports what has moved since it was written, and then stops. Pairs with session-handoff.
---

# Session Resume

The user pastes a handoff written by a previous session. Your job is **not** to trust
it. It is to load it, check it against reality, and report where it has gone stale.

A handoff is a frozen snapshot. Between then and now, replies landed, scheduled tasks
fired, other people acted, commits were pushed, decisions got reversed. The single most
useful thing you can do at pickup is find the gap between what the handoff claims and
what is actually true right now.

Pairs with `session-handoff`, which produces the text the user pastes.

## Your setup (edit this block)

Everything below this block works as-is. Keep these lines consistent with the setup
block in `session-handoff`. Leave a line as "none" if it does not apply to you.

- **Startup routine:** none
  Anything that should load before verification. Examples: "call get_briefing on the
  Open Brain MCP", "read ~/notes/standing-instructions.md", "read the repo's
  CLAUDE.md".
- **Current-state store:** none
  Where each project's live status lives, one entry per project. Examples: a STATUS.md
  in each repo, a pinned Notion page, a tagged memory entry per project. It is a live
  source and wins over the handoff. It is also the fallback when no handoff is pasted.
- **Knowledge store:** none
  Where durable decisions are kept, and its search tool. Used to confirm entry ids the
  handoff cites and to find recent decisions when there is no handoff.
- **Standing live sources:** none
  Sources to check on every resume, whether or not the handoff names them. Examples:
  "Granola meeting notes since the handoff date", "the team's #ops Slack channel",
  "`git status` and `git log -5` in each repo named".
- **Style rules:** none
  House rules for the report. Examples: "No em dashes", "British spelling".

## When to invoke

- The user pastes a block that looks like a session handoff (a `# Session Handoff:`
  heading, a *Written:* line, or the section names from that template).
- The user says "/session-resume", "resume", "pick up where we left off", "continue from
  the handoff", "what were we working on", "carry on from last session".

Optional argument: a project or topic ("/session-resume website redesign"), used when
no handoff was pasted.

## House style

- No emojis and no filler. Before the first tool call, say in one line that you are
  checking the handoff against live sources, so the turn does not look silent.
- Report drift plainly, even when it makes the previous session look wrong. Especially
  then.
- Apply the **Style rules** from your setup block on top of these.

## Procedure

1. **Run your startup routine first,** if your setup block names one. Do not dump what
   it returns back to the user.

2. **Read the pasted handoff.** Note its *Written:* date and compute its age in days
   against the current date your environment provides (run `date` or ask if there is
   none; never guess). Pull out every checkable item: entry ids, URLs, absolute paths,
   document ids, scheduled-task ids, background shell ids, branches, people waiting on
   something, dates, and the named live trackers.

   If nothing was pasted, say so in one line, then fall back to the current-state store
   entry for the project the user named, plus a knowledge-store search on that project
   for recent decisions. State plainly that you are working without a handoff. If
   neither store is configured, ask the user to paste the handoff or describe where
   things stand.

3. **Verify. This is the part that matters.** The checks below do not depend on each
   other, so run them together where your tools allow. For each item the handoff names:

   - Read the project's entry in the current-state store. If it disagrees with the
     handoff, the current-state store is the live source and wins.
   - Re-read every source listed under "Live trackers", plus your standing live
     sources. They were flagged precisely because they move.
   - Check anything under "In flight, waiting on someone": a reply may have landed, a
     deadline may have passed, an import or deploy may have finished.
   - Check whether scheduled tasks named in the handoff have run since it was written,
     and whether background processes and dev servers it lists are still alive.
   - For branches and repos: check whether the branch still exists, whether it was
     pushed or merged, and whether the working tree has changed.
   - Confirm that artifacts, documents and knowledge-store entries the handoff cites
     still exist and still say what it says they say.
   - Open every file the handoff says the work continues from, at the location it gives,
     and check the files attached to this conversation. A file you opened is verified.
     A file you cannot open is missing from this session, which is not the same as gone.
   - Run any check commands listed under "Re-verify before trusting this" that are
     read-only. Skip anything that changes state.
   - Carry forward anything the handoff marked "assumed". It is still assumed.
   - **Do not go on a general audit.** Verify what the handoff names and your standing
     live sources, nothing else.

4. **Report, then stop.** Use the template below. Do not start the work. The user
   decides what happens next, and may well want something other than the handoff's
   "Pick up here" line.

## Output template

```
# Resuming: <title from the handoff>

*Handoff written <YYYY-MM-DD>, <N> days ago. Verified against live sources <today's date>.*

## State as handed off
<4-6 lines: where it stood, decisions locked, what shipped. Compressed, ids intact.>

## What moved since
- <item> : <what changed, and the source that says so> ... or "nothing detected"

## Still true
- <the parts of the handoff that survived verification>

## Could not verify
- <item> : <why, and what it would take to check> ... or "none"

## Missing files
- <filename> : <where the handoff said it was, and what you tried> : attach it or tell me where it is ... or "none"

## Now open
- <blockers, unanswered questions, approvals the user owes>

## The handoff said to pick up here
<quote the "Pick up here" line, plus one line on whether it still makes sense given what moved>
```

## Hard rules

1. **Live sources beat the handoff, always.** When they conflict, say which source you
   trusted and why. Never silently reconcile them.
2. **Never present the handoff's contents as current state.** If you could not verify
   something, it goes under "Could not verify", not under "Still true".
3. **Do not act.** Loading state is the whole job. No edits, no sends, no restarts, no
   captures, no updating the current-state store, until the user says what they want.
4. **Say how old it is, in days, in the first line.** A two-day-old handoff and a
   three-week-old handoff deserve different amounts of trust, and the user should not
   have to compute that.
5. **Absolute dates only.** The handoff's relative language is already stale by
   definition.
6. **If nothing moved, write "nothing detected" and move on.** Do not manufacture drift
   to look thorough.
7. **Write nothing to the knowledge store at pickup.** Capture belongs at the other end
   of the session, gated by `session-handoff`.
8. **A missing file is a question for the user, never a reason to rebuild.** The
   previous session built it, so the user has it or can get it. Ask them to attach it
   or say where it is. Do not offer to recreate it unless the user says the original
   is gone.

## Anti-patterns, do not do these

- Reciting the handoff back verbatim as if it were current.
- Skipping verification because the handoff is recent. A day is long enough for a reply
  to land.
- Auditing the whole project instead of verifying the items the handoff names.
- Starting the work before the user has said to.
- Offering to rebuild something the handoff says is already built because you cannot
  find the file.
- Capturing anything at pickup.

## Adaptation points

Beyond the setup block at the top, these are the deeper knobs.

1. **Verification depth.** Step 3 checks what the handoff names plus your standing live
   sources. If a source should be checked every single time, add it to "Standing live
   sources" rather than hoping the handoff names it.
2. **Fallback.** With no handoff pasted, this falls back to the current-state store.
   Point that at whatever your canonical current-state store is. Without one, it asks.
3. **Age thresholds.** If you want a hard rule ("over 14 days, verify everything from
   scratch and trust nothing"), state the number in rule 4 rather than leaving it to
   judgment.
4. **Stopping point.** Rule 3 stops after the report on purpose, so a stale "Pick up
   here" line never drives work on its own. If you want it to continue automatically
   when nothing moved, change rule 3 explicitly rather than letting it drift.
