---
name: session-handoff
description: Use when the user says "session handoff", "/session-handoff", "wrap up session", "hand off", "handoff summary", "summarize before I start a new chat", "summarize before I clear", or is about to end a conversation and continue the same work in a fresh one. Prints a structured handoff in chat for the user to paste into the next session, then (optionally) proposes the few durable decisions worth saving to a knowledge store. Pairs with session-resume.
---

# Session Handoff

Two separate jobs, in this order, and they must not be blurred together:

1. **The handoff.** A chat-only continuity payload the user pastes into the next
   session. It is written for a future instance of you, not for a stakeholder, and it
   is never saved anywhere.
2. **The capture pass (optional).** A tightly gated proposal of the few durable
   decisions this session produced, saved to the user's knowledge store only after
   they approve. Skipped entirely if no knowledge store is configured below.

Most of a session is not worth remembering. The handoff carries the transient state.
The knowledge store gets only what a future session would be wrong without. **Zero
captures is a normal and frequent outcome.**

Pairs with `session-resume`, which checks this handoff against live sources at the
start of the next session.

## Your setup (edit this block)

Everything below this block works as-is. These lines are the only things most people
need to change. Leave a line as "none" if it does not apply to you.

- **Knowledge store:** none
  Where durable decisions get saved, and the tools to search, create and update entries.
  Examples: "Open Brain MCP (search_thoughts, capture_thought, update_thought)",
  "Notion database 'Decisions'", "a DECISIONS.md file in each repo",
  "Claude Code auto-memory". With "none", Part 2 is skipped.
- **Current-state store:** none
  Where each project's live status lives, one entry per project, updated in place.
  Examples: a STATUS.md in each repo, a pinned Notion page, a tagged memory entry per
  project. Treated as a live tracker that outranks the handoff.
- **Capture limits:** none
  Rules your store enforces, such as a character ceiling per entry, required tags or
  prefixes, or naming conventions. Part 2 follows them.
- **Style rules:** none
  House rules for every handoff. Examples: "No em dashes", "British spelling",
  "Write dates as DD Month YYYY".

## When to invoke

The user says "/session-handoff", "session handoff", "wrap up session", "hand off",
"handoff summary", "let's wrap up", "I'm going to start a fresh chat", "summarize before
I clear", or any near equivalent. Also invoke proactively if the user says they are
about to open a new conversation (or clear context) on work that is still in flight.

## House style

- No emojis, no hype, no "great progress today".
- Concrete: names, ids, URLs, absolute paths, dates, who owes what.
- The reader is a fresh session with none of this conversation. Write full sentences,
  and do not use a label, nickname or abbreviation coined during this session unless
  the handoff defines it.
- Tone of a seasoned operator handing off at end of shift.
- Apply the **Style rules** from your setup block on top of these.

---

# Part 1: the handoff (chat only)

## How to produce it

1. **Review the full conversation**, not the last few turns. Handoffs miss things when
   they only summarize recent context.

2. **Pull state from these sources, in this order.** Use the ones that exist in your
   environment and skip the rest. A coding agent will mostly have files, shells and
   git. A chat or desktop assistant will mostly have connectors, published artifacts
   and scheduled tasks. Many sessions have both.

   - **Plan and task state.** A plan file that drove the session (name it first), the
     todo or task list, anything pending or in progress.
   - **Deliverables produced this session.** Files written or sent to the user (exact
     names and absolute paths), artifacts or pages published (**full URLs, always**),
     documents created or edited in a connected app such as Google Drive or Notion
     (title plus id or URL), commits and branches pushed.
   - **Working files the next session needs.** Anything built this session that the
     work continues from: drafts, exports, builds, zips, generated folders. For each,
     note where it lives right now. Step 3 decides what to do about it.
   - **Knowledge written this session.** Memory files touched, project docs written,
     and any knowledge-store entries created or updated (ids included, and the ones
     Part 2 is about to add).
   - **Live trackers** the session read or wrote: the current-state store from your
     setup block, a STATUS or open-items file, a planning directory, a meeting-notes
     store, an external dashboard. These are authoritative and outrank the handoff on
     any conflict.
   - **Running processes.** Background shells you started (shell id, what it is, how to
     stop it), dev servers and ports, open worktrees.
   - **Scheduled tasks.** Cron jobs, timers, cloud or app scheduled tasks created,
     changed or relied on: name, id, cadence, host, how to inspect it. Only ones known
     from this session.
   - **External actions in flight.** Emails drafted or sent, messages queued, imports
     started, deploys, API changes, anything now sitting with another person or system.
     Name the person or system and the date it went out.
   - **Unresolved questions in both directions.** Things you asked that never got a
     clear answer, and things the user asked that got deflected.

3. **Run the reachability check.** The next session may start with nothing: a
   different working directory, an empty workspace, no access to this chat's
   attachments or to files sent in this chat. A filename alone gives it nothing to
   open. For every file from step 2 that the next session needs:

   - **Already in a durable place** (a folder on the user's computer, a pushed commit,
     a published artifact, Drive or Notion, a project doc): record the exact absolute
     path, URL or id, and confirm it by reading it back or listing it. Do not record a
     location from memory.
   - **Session-only** (a temporary workspace, an upload, something only sent in chat):
     move it somewhere durable before printing the handoff. Use a home this work
     already has: the project folder, the repo, the Drive folder already in use. Then
     confirm it landed.
   - **No durable home available:** send the file in chat one more time as a single
     bundle and list it under "Attach with this handoff". The user carries it across by
     hand.

   For a zip, build or other bundle, also record the version, what is inside (top-level
   contents, file count) and whether it is complete, so the next session can confirm it
   has the right one and knows not to rebuild it.

   If the attach list is not "none", say so in one line right after the handoff block:
   which files to attach when pasting it.

4. **Do not go auditing.** This is synthesis of THIS session. No broad searches, no
   `git log` sweeps, no re-reading every project doc to rediscover work. If you did
   not touch it this session, it does not belong here.

## Output template, use exactly this structure, every time

```
# Session Handoff: <one-line title of what this session was about>

*Written: <YYYY-MM-DD HH:MM timezone, from the current date your environment provides, never guessed>*

## Attach with this handoff
- <exact filename> : <what it is, and why the next session needs it> ... or "none"

## Where it started
<2-3 sentences: what the user asked for, and the framing or constraints that emerged>

## Decisions locked + what shipped
- <decision or change> : <why, and where it now lives (absolute path, id or URL)>
- Set aside: <approach tried or rejected> : <why, so the next session does not retry it> ... or "none"
- ...

## Key context for the next session
- Plan file: <absolute path, read this first> ... or "none"
- Knowledge store: <entry ids captured or updated this session + one-line gist each> ... or "none"
- Memory and project docs: <paths written or read> ... or "none"
- Live trackers (these outrank this handoff on conflict): <name them> ... or "none"
- Files + artifacts: <exact name : where a fresh session can open it (absolute path, URL or id) : state (complete or partial, version)> ... or "none"

## Running state
- Background processes: <shell id + what it is + how to stop it> ... or "none"
- Dev servers / ports: <url + port> ... or "none"
- Branches / worktrees: <repo, branch, pushed or local-only> ... or "none"
- Scheduled tasks: <name + id + cadence + where it runs + what it does> ... or "none"
- In flight, waiting on someone: <what, who, since when> ... or "none"
- Connections this session depended on: <MCP servers, connected apps, accounts, devices> ... or "none"
- Approvals the user still owes: <what is blocked on their yes> ... or "none"

## Re-verify before trusting this
- <live source or check command> : <what to re-read or run, the expected result, and why it may have moved since this was written>
- ...

## Deferred + open questions
- Deferred: <item> : <why pushed to later>
- Open: <question needing the user's input> : <context>

## Pick up here
<1-2 sentences: the single most likely next action for a fresh session>
```

## Hard rules for Part 1

1. **Chat output only. Never write the handoff to a file, a doc, or the knowledge
   store.** The user pastes it into the next session by hand. This is deliberate: a
   stored handoff goes stale and gets mistaken for current state. Saving work files in
   the reachability check is a different thing: that stores the work, not the handoff.
2. **Never invent state.** If a section has nothing to report, write "none". Do not
   omit the section. Structure stability is the whole point: it lets the next session
   tell "nothing is running" apart from "the handoff forgot to check".
3. **Ids, URLs and absolute paths are load-bearing.** A published URL, a document id, a
   scheduled-task id, a background shell id, a knowledge-store entry id and an absolute
   path cannot be rediscovered cheaply by a fresh session. If it appeared this session,
   it appears in the handoff. Never list a file by relative path.
4. **Absolute dates only, and stamp the handoff.** Convert every relative date
   ("tomorrow", "next week") to an absolute date using the current date your environment
   provides. The next session may read this days later. The *Written:* line is
   mandatory. If your environment gives you no current date, run `date` or ask; never
   guess.
5. **Live trackers win.** The world keeps moving after this is written: replies land,
   scheduled jobs fire, teammates push. Name the live sources and state plainly that
   they override the handoff.
6. **Flag cross-system and ownership boundaries.** If the session touched or deferred
   work belonging to a different project, repo, account or person, say so and name
   where it belongs. Conflating two codebases or two clients sends the next session to
   the wrong place.
7. **Say what is unverified.** Mark assumptions as assumed. A handoff that launders a
   guess into a fact is worse than no handoff.
8. **Every file the next session needs is reachable or on the attach list.** "In chat",
   "in the workspace" and a bare filename are not locations. If a fresh session cannot
   open the file from what the handoff says, the handoff is not finished.
9. **Say what is already built.** Mark finished work as complete, with its location, so
   the next session continues from it instead of offering to rebuild it.

---

# Part 2: the capture pass (proposal first, never automatic)

Skip this part entirely if **Knowledge store** in your setup block is "none". Say
nothing about it in that case.

Otherwise run it after the handoff is printed. Its purpose is to save **decisions and
progress**, not the session.

## The bar

A candidate earns an entry only if it clears **all four**:

1. **It is a decision, a finding, or a shipped change**, not a discussion or a plan.
2. **A future session would be wrong, or would redo work, without it.** If forgetting it
   costs nothing, it is not durable.
3. **It carries its own reasoning.** What AND why. A decision without the why invites a
   future session to reverse it.
4. **It is not already in the store.** Search first. If an entry already covers it,
   update that entry in place rather than adding a second one.

## Never capture

- Session narrative. "We discussed X", "reviewed the options", "made progress on Y".
- Anything already covered by the project's entry in the current-state store. Update
  that in place instead.
- Open questions, TBDs, next steps, plans not yet acted on. Those are not facts. They
  live in the chat handoff and they expire.
- Work in progress with no decision attached.
- Your own conclusions, recommendations or research output. Only what the user decided
  or what actually shipped.
- The handoff itself, in whole or in part.
- Restatements of something the user already has written down elsewhere.

## Procedure

1. Identify candidates against the bar above. **Expect zero, one, or two. Three or more
   from a single session is rare and usually means narrative crept in.**
2. If there are none, say exactly this and stop: "Nothing from this session clears the
   capture bar." Do not manufacture a capture to look productive.
3. Search the knowledge store for each surviving candidate to check it is not already
   held.
4. **Propose before writing.** List each candidate in chat as: the exact text you intend
   to save, plus one line on whether it is new or an update to an existing entry id.
   Then ask for a yes.
5. On approval, write them. Each entry is a standalone statement that makes sense months
   later with no surrounding context: specific names, dates, numbers, ids, and the
   reasoning. Follow the **Capture limits** from your setup block.
6. **Never create a per-session status entry.** Current state lives in one entry per
   project in the current-state store, updated in place.
7. If a project's current-state entry is now out of date, ask once whether to update it
   in place, and update rather than create.
8. Report the resulting entry ids back in chat so they can be pasted into the next
   session alongside the handoff.

## Hard rules for Part 2

1. **Nothing is written without an explicit yes.** The proposal step is the entire
   anti-clutter mechanism. Do not skip it because the capture looks obviously good.
2. **Zero captures is a success, not a failure.** Most sessions produce no durable fact.
3. **One entry per decision.** Do not bundle three unrelated decisions into one entry to
   keep the count down, and do not split one decision across three.
4. **If it will not fit your store's limit, it is not one entry.** Either it is really
   several decisions, or it is document-grade and belongs wherever your setup keeps
   long-form material. Do not route a session summary there as a workaround.

## Anti-patterns, do not do these

- Saving the handoff anywhere. Part 1 is chat-only by design.
- Capturing "what happened this session" as an entry.
- Writing captures without proposing them first.
- Padding the capture list so the session feels productive.
- Creating a second current-state entry for a project that already has one.
- Summarizing the last three turns and calling it a handoff.
- Naming a file without saying where a fresh session can open it.
- Leaving the only copy of a build in a temporary workspace or the chat.
- Adding a "what went well / what went poorly" retrospective. This is not a retro.
- Recommending next steps beyond the single "Pick up here" line.

## Adaptation points

Beyond the setup block at the top, these are the deeper knobs.

1. **Template sections (Part 1).** The structure is fixed so handoffs are comparable
   across sessions, which is why empty sections say "none" rather than disappearing.
   Add a section if your work needs one (for example "Deploys this session" or "Open
   PRs"), but add it to the template rather than leaving it to per-session judgment.
   Delete lines that never apply to you (a non-coder can drop "Dev servers / ports").
2. **Sources (Part 1, step 2).** If you have standing sources that should be reported
   every time (a specific dashboard, a CRM, a meeting-notes app), name them in step 2.
   If your projects share a standard check such as `make verify`, put it in the
   "Re-verify" template line.
3. **The bar (Part 2).** The four tests are the anti-clutter mechanism. Tighten them
   before loosening them. If clutter still accumulates, add a fifth test rather than
   relaxing the proposal step.
4. **Chat-only rule.** Rule 1 of Part 1 is load-bearing: handoffs written to files go
   stale and get read as current state. If you want one archived, paste it yourself
   rather than loosening the rule.
