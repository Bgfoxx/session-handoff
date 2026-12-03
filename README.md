# session-handoff + session-resume

Two paired skills for Claude (Claude Code, the Claude apps, or any agent that reads
`SKILL.md` files) that let you end a long conversation and pick the same work up in a
fresh one without losing anything, and without trusting stale notes.

- **`session-handoff`** runs at the end. It prints a fixed-structure handoff in chat for
  you to paste into the next session, makes sure every file the next session needs is
  actually reachable, and then (optionally) proposes the one or two durable decisions
  worth saving to your knowledge store. Nothing is saved without your yes.
- **`session-resume`** runs at the start. You paste the handoff, and instead of trusting
  it, it checks every claim against live sources, tells you what moved since it was
  written, and then stops so you decide what happens next.

The handoff is written for a future instance of the agent, not for a stakeholder. It is
a context artifact, not a status report: terse, concrete, absolute paths and dates, ids
included, no retrospective, no hype.

---

## Install

### Claude Code

```sh
git clone https://github.com/Bgfoxx/session-handoff.git && cd session-handoff
./install.sh              # both skills -> ~/.claude/skills/
./install.sh --project    # both skills -> ./.claude/skills/ (commit to share with your team)
./install.sh session-handoff   # just one of them
```

Start a new Claude Code session and run `/session-handoff` or `/session-resume` to
confirm they registered.

### Claude apps (web and desktop)

```sh
./install.sh --zip        # builds dist/session-handoff.zip and dist/session-resume.zip
```

Upload each zip as a custom skill in the Claude app. Edit the setup block (below) before
zipping so your uploaded copy is already customized.

> Upgrading from the first version of this repo: `SKILL.md` used to sit at the repo
> root, so cloning straight into `~/.claude/skills/session-handoff` worked. The skills now
> live under `skills/`. Use `./install.sh --force` instead.

---

## Customize (two minutes)

Each `SKILL.md` opens with a **Your setup** block. It works as-is with every line set to
"none". Fill in what applies to you:

| Setting | What it is | Example |
|---|---|---|
| Knowledge store | Where durable decisions are saved, and the tools to search and write it. With "none", the capture pass is skipped. | Open Brain MCP, a Notion database, a `DECISIONS.md` per repo, Claude Code auto-memory |
| Current-state store | One live status entry per project, updated in place. Treated as a source that outranks any handoff. | `STATUS.md` in each repo, a pinned Notion page |
| Capture limits | Rules your store enforces. | "2000 characters max", "tag every entry with the project name" |
| Startup routine (resume only) | What to load before verifying. | "read `~/notes/standing-instructions.md`" |
| Standing live sources (resume only) | Checked on every resume, whether the handoff names them or not. | meeting notes since the handoff date, `git status` in each named repo |
| Style rules | House rules for the output. | "No em dashes", "British spelling" |

Keep the two setup blocks consistent with each other. Deeper knobs are listed under
**Adaptation points** at the end of each skill.

---

## What the handoff looks like

```
# Session Handoff: <what this session was about>
*Written: <absolute timestamp>*

## Attach with this handoff
## Where it started
## Decisions locked + what shipped
## Key context for the next session
## Running state
## Re-verify before trusting this
## Deferred + open questions
## Pick up here
```

The structure never varies. Sections with nothing to report say "none" rather than
disappearing, so the next session can tell "nothing is running" apart from "the handoff
forgot to check". Lines that never apply to your work (dev servers for a non-coder, say)
can be deleted from the template once, in the skill.

And the resume report:

```
# Resuming: <title>
*Handoff written <date>, <N> days ago. Verified against live sources <today>.*

## State as handed off
## What moved since
## Still true
## Could not verify
## Missing files
## Now open
## The handoff said to pick up here
```

---

## Why it is built this way

- **Chat-only handoff.** A handoff saved to a file or a memory store goes stale and then
  gets read as current state. You paste it by hand; that is the point.
- **Live sources win.** Replies land, scheduled jobs fire, teammates push. The handoff
  names its live trackers, and resume re-reads them and says plainly when they disagree.
- **Reachability check.** The next session often starts with an empty workspace. A bare
  filename is not a location. Every file the next session needs is either at a confirmed
  durable path or URL, or sent once more and listed under "Attach with this handoff".
- **Ids are load-bearing.** Artifact URLs, document ids, scheduled-task ids, background
  shell ids and absolute paths cannot be rediscovered cheaply, so they always appear.
- **Absolute dates, timestamped.** "Tomorrow" is silently wrong when the next session
  reads it three days later.
- **Gated capture.** Most sessions produce nothing worth remembering. The capture pass
  holds candidates to a four-part bar (a decision or shipped change, costly to forget,
  carries its why, not already stored), proposes them, and writes only on your yes.
  Zero captures is the common, correct outcome.
- **Resume reports, then stops.** It never starts work off a stale "Pick up here" line,
  and it never rebuilds a file it cannot find: it asks you for it.

---

## License

CC0 / public domain. Take it, fork it, rename it, ship it.
