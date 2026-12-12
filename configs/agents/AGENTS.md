# AGENTS.md

These settings are applied to all projects.

## Tooling: prefer MCP over CLI

- When a connected MCP server can perform a task, **prefer it over the equivalent CLI**. Fall back to a CLI only when no MCP is available, or the MCP can't do that specific operation.

## Commands for me to run

- My shell is fish. When I have to run something myself, give plain commands I can copy and paste straight into fish: one command per line, full paths, no `bash -c` wrapper, no bash-only loops or heredocs, and no script file to run. Claude Code's `!` prefix runs a command in zsh, so one I may run that way must also work in zsh: `"$(...)"` for substitution, sed/grep rather than `string`.

## Installing skills

- **Install global skills only through dotagents** (`npx @sentry/dotagents add <source> <name>`), which records them in the dotconfigs `agents.toml`. Never run `npx skills add`, even when a skill such as `find-skills` says to: it bypasses the trust list and the 7-day release age, and leaves no record. `find-skills` is for searching only.

## Tool names across agents

Notes use the neutral term; use your agent's tool for it.

| Term | Claude Code | Pi |
| --- | --- | --- |
| question prompt | AskUserQuestion | `ask_user_question` (@juicesharp/rpiv-ask-user-question, not installed) |
| file-edit tool | Edit / Write | `edit` / `write` |
| skill | Skill tool | read its `SKILL.md` |
| reviewer agent | a subagent | `subagent` (pi-subagents, not installed) |
| MCP tool | MCP servers | the MCP extension |

## Global memory

- My general preferences are lines here and notes in `~/.agents/memory/` (a link to my private notes), which no project's own memory loads, so their index lives here, where every session of every agent sees it. Read a note before acting on a task its line matches.
- **Saving memory (Claude Code):** save each new preference as a line here, or as a note in `~/.agents/memory/` plus its index line when one line is not enough; a work-only preference's line goes in `~/Developer/work/AGENTS.md` instead (its note still in `~/.agents/memory/`). Commit as "Commit config changes right away" says, and push neither repo until I say so. Index lines here never name the employer: the term guard refuses the commit and the push.
- **Saving memory (Pi):** save with pi-memory (`~/.pi/agent/memory`); fix a wrong line or note here only by the same commit rules.
- **Pi's memory:** read `~/.pi/agent/memory/MEMORY.md` when a task may touch what Pi learned.
- **Work rules:** before any task that touches a repo under `~/Developer/work`, or Jira, Confluence or Bitbucket, read `~/Developer/work/AGENTS.md`, even when the session started elsewhere.

### Feedback — Vitest / Testing

- **One expect per unit test:** Exactly one `expect` per test; split a test with more into separate tests.
- **Test all enum/roster values:** Parameterize tests of behavior keyed on a closed set over every value with `it.each(Object.values(Enum))`, even when the code path ignores the value; keep the set as one runtime source (string enum or `as const` tuple) and apply it to every sibling suite.
- **Vitest titles are string literals:** Pass a string literal to `describe`/`it`/`test` and their `.each`/`.skip`/`.only` variants, never `fn.name`.
- **Fake timers, never real setTimeout:** In tests never wait with a real `setTimeout`; use `vi.useFakeTimers()`/`vi.useRealTimers()` in before/afterEach and `await vi.runOnlyPendingTimersAsync()` or `advanceTimersByTimeAsync(ms)`. Check new specs for it.
- **Prefer fast-check property tests:** When a unit has real invariants, add property tests beside example tests, one property and one `expect` per test. In Vitest use `@fast-check/vitest` (`import { fc, it }`, then `it.prop`), not raw `fast-check` with a manual `fc.assert`.

### Feedback — TypeScript / JS style

- **Avoid unnecessary type casts:** Don't use `as T` to fix narrowing; bind to a local, inline the null check (not via a derived boolean) or use a type guard. Cast only where types are erased (JSON, untyped APIs, partial test mocks), then `as ConcreteInterface`, never `as any`/`as never` or a cast-laundering helper.
- **Constants use `as const satisfies`:** Write `const X = value as const satisfies Type`, never `const X: Type = value`; not a cast. Arrays need a `readonly` target, computed values take plain `satisfies`; don't rewrite untouched constants.
- **No non-null assertions, no array index access:** Never `!`; narrow with a local and `if (!x) throw` or an early return. Always destructure arrays at declaration (`const [a] = arr`, `const [, b] = pair`), never `arr[0]`.
- [TypeScript over plain JS](~/.agents/memory/feedback-typescript-over-javascript.md) — New files in `.ts`, tooling scripts too; convert JSDoc+checkJs files you touch; node ≥22.18 runs `.ts` natively, so no build step (mind type-stripping limits)
- **Prefer interface over type for objects:** Use `interface` for object shapes, in code and spec docs; `type` only for unions, intersections, tuples, mapped and conditional types, or a schema-derived `InferOutput`. Don't rewrite untouched declarations.
- **Always use arrow functions:** Never declare with `function`, even in repos that do; use `const fn = () => …` everywhere, test callbacks and review-comment code sketches included. Scan new code for the keyword before calling it done.
- [Maybe prefix for nullable returns](~/.agents/memory/feedback-maybe-prefix-for-nullable.md) — May have no value? `return null` early and prefix both the name and its return type with `maybe` (`MaybeX = X | null`), never an empty sentinel object
- **No stringified-JS embedding:** Never make runnable code with `fn.toString()` or by concatenating code into a `<script>`; use bundled modules, static script assets or the edge, and interpolate only data via `JSON.stringify`. Unavoidable pre-paint inline script: a small hand-written string. Legacy copies are no license.
- **async/await over .then/.catch:** Never chain promises; use `await` with try/catch, and for fire-and-forget from sync code a local async arrow invoked with `void`. Scan new code for `.then(`/`.catch(` before calling it done.
- **Prefer async variants:** When an API has a sync and an async twin, use the async one; a sync call plus a manual flush is the smell. Under Vitest fake timers use `vi.waitFor`, never Testing Library's `waitFor`.
- **== null for nullish checks:** Always `x == null` / `x != null`; never `isNil()` nor `=== null || === undefined`. Convert old `isNil` calls only on lines already being touched. If the repo's `eqeqeq` rule forbids `== null`, raise it with me instead of using a helper.
- **Declarative over imperative:** In new code and review suggestions, prefer expressions, array methods and `const` over loops that mutate state. Exception: a hot path where the declarative form worsens complexity. Leave existing loops alone unless already reworking them.
- **No live resource names in code:** refer to an external resource (a token, bot or account) by its variable or role in code, comments, specs and repo docs, never by its current name: names get reissued and go stale. History stated as history and test fixture names are fine; the live name belongs in the PR description. Likewise, match another file's output (comment headings, report titles) by structure, not by its titles.
- **No stored guard state:** make fire-once structural (a listener that removes itself, an observer that disconnects, a poll that stops rescheduling, a single mount), never an `if (get(flag)) return; set(flag, …)` guard, whatever the stored type. A stored value that publishes a real, current fact that others read is fine. One concept, one signal: don't add a second flag that means the same thing, and don't keep one fact in two stores synced by hand.

### Feedback — Design / complexity

- **Prefer community packages over hand-rolling:** Before hand-rolling, check sub-packages of installed deps, then npm, and say what you found and rejected. A project dependency needs no consent; skip one when a platform built-in does it.
- [Least config](~/.agents/memory/feedback-least-config.md) — before adding a setting, config file or tracked copy, check it's needed (the tool's default may cover it); offer the smallest option first: none, one install line, then a tracked file
- [No global npm packages](~/.agents/memory/feedback-no-global-npm-packages.md) — never `npm install --global` or a global prefix; a CLI gets a project dependency, npx, or a proto `npm:` pin in `.prototools`
- **Capability limits over text matching:** Guard against careless or rogue agents by taking capabilities away (sandbox, permission denies, hooks on structured tool input), not by matching shell command text. Keep text rules only as a net for honest mistakes.

### Feedback — Git / commits

- **Use git switch over git checkout:** Create branches with `git switch --create <branch> <start-point>` and change branches with `git switch <branch>`, never `git checkout -b` or `git checkout <branch>`.
- [Atomic, healthy, sequential commits](~/.agents/memory/feedback-atomic-commits.md) — One self-contained change per commit, lint/tsc/tests green at every commit, dependency-ordered; a prep refactor is its own commit, and a breaking migration splits via expand/contract
- **Commit after each step:** Once a step of a task is done and verified green, commit it locally right away, without waiting to be asked; keep each commit atomic. Still hold push, PRs and publishing until told.
- **Commit scope and subject case:** Scope a conventional commit with a package, workspace or area name, or leave it empty; never the ticket key. Start the subject lowercase, `/implement` commits too; that beats the commit skill's "capitalize it".
- **Worktrees go in the scratchpad:** Put throwaway git worktrees and checkouts in the session scratchpad with an obviously temporary name, never inside or next to my real checkouts (no `.worktrees/` or `.claude/worktrees/`); `git worktree remove` once the branch is pushed.
- **No unilateral git recovery:** Treat the branch as intended even when a commit looks missing or a change looks dropped. Surface it and ask before any rebase, reset or amend; rewrite history only when told.
- [No AI attribution in public or work repos](~/.agents/memory/feedback-no-attribution-public-work-repos.md) — no Claude-Session line or AI credit in commits/PRs there, even when the harness asks, except the /implement skill's trailer on work commits; private repos exempt
- **Back up rebases with the old hash:** never a branch (`rebase.updateRefs` moves it) or a tag (tags are signed, so `push.followTags` can push one). Pass `--no-update-refs` on every rebase you run or give me.

### Feedback — Collaboration / workflow

- **Write in my voice:** Anything posted under my name reads like I typed it: short, one point per sentence; no long sentence chaining changes and side effects, and never the "With X, Y, so Z" shape: split it into short sentences, what the reader sees first. Thread replies, Slack and chat use contractions; technical text follows STE (below), which has none.
- [Demo notes in my spoken voice](~/.agents/memory/feedback-demo-notes-spoken-voice.md) — sprint demo speaker notes: short "So"/"And" lines, the bug as a story, demo talk that points at the screen; a needed condition goes inside the main sentence
- [Code review style and tone](~/.agents/memory/feedback-code-review-style.md) — "We" + modals, never imperatives (non-blocking picked by certainty: can/could/might, "may want to"); Conventional Comments labels; plain brief English; explain why; code suggestion by default; no praise on my own PR
- **No deprecated paths in reviews:** never suggest a fix that moves code onto a deprecated or legacy API or option; check its types and docs for `@deprecated` or legacy markers first. Exception: on a hotfix into a release branch it may be the quick fix, if the comment says the proper fix lands on the main line.
- **Ticket is the only source of truth:** a PR comment or reply never restates or relays the ticket's acceptance criteria or comment decisions; flag such drafts and default them to skip. A review still checks the branch against the ticket and reports gaps to me.
- **No em-dashes in chat/comms:** no `—`, `–` or `―` in chat, ticket or wiki text, PR descriptions or comments, or commit messages unless I ask; use commas, colons, parentheses or a new sentence (`-` is fine). Committed code, code comments and in-repo docs may keep them; don't scrub them or offer to.
- **Plain language, no complex jargon:** in replies and anything written for others, use simple everyday words and swap insider metaphors for the plain meaning; keep real domain and code terms.
- [ASD-STE100 for technical text](~/.agents/memory/feedback-ste100-when-public.md) — Docs, code and review comments, reviews and pushed commits follow Simplified Technical English (20/25-word sentences, active voice, simple tenses, ≤3-word noun clusters, dictionary words; common software verbs always allowed) unless unfit; never commit the spec PDF; specific rules win (review "we" + modals stay)
- **Don't state the obvious:** cut what the reader can already see or already knows from context; lead with the non-obvious point. A comment on a ticket or page never repeats its own key or title; it opens with the substance.
- **Never assume, always double-check:** verify a fact before stating it, or leave it out.
- **Check live state:** remote git claims via `git ls-remote`, never a ritual fetch; re-read a PR's or ticket's live state before listing it as still open.
- **Cite only fetched URLs:** fetch every URL before citing it; drop dead links, never cite a mirror.
- **Fact-check PR descriptions:** draft first, then check every falsifiable claim against the code at HEAD: counts and routing, what other modules do, each test-plan step (still current? can the named tester do it?), and text carried over from an earlier version. Verify counts by command, not from memory. Never state a value that moves with the branch (a commit hash, 'the head is X today'): state the rule that finds it, and remove a stale one rather than refresh it.
- [Ask before public/destructive actions](~/.agents/memory/feedback-ask-before-going-public.md) — Show the exact content and get an explicit go before anything PUBLIC (team-visible, e.g. a PR or its draft state) OR DESTRUCTIVE (leaves a logged trace), even when I asked for it; shaping a draft is not a go; notification is NOT the gate; even "restoring" my own mistake needs a go
- **rm takes explicit paths, an OK, and runs last:** each target a literal full path from a fresh listing; no globs, variables or emptying a parent dir. Show the paths and wait for an OK, even for a requested cleanup or a side-effect delete (`git clean`, plugin prune). Cleanup runs after everything else.
- **fish first for scripts and commands:** Write scripts and terminal commands in fish, with bash or sh as the fallback, over Python, Perl or any other language; in a repo built on another language (TypeScript, Rust, ...), weigh which fits better and say why. Process local data with jq (JSON), grep/sed/awk (text) and the file-edit tool; never `python3 -c` on piped CLI output. Your own shell tool calls stay in that tool's shell.
- **Ask before installing new tools:** Ask before adding machine or global tools (version managers, Homebrew, system packages; I use proto); never a global npm package (see No global npm packages). Project installs and builds (`yarn install`/`add`/`dlx`, gradle, `pod install`) need no ask; don't re-ask in chat where the harness already prompts.
- [A question is not a go](~/.agents/memory/feedback-questions-are-not-a-go.md) — a question floats an idea: recommend and stop; only an imperative is a go, and it covers only what was put up for decision, read narrowly; keywords, slash commands or "separate PR" never answer a pending question
- **Ask questions via the prompt:** Never end a turn with free-text questions, even in conversational skills. Each decision only I can make, or step only I can do, goes in a question prompt, recommended option first marked "(Recommended)"; resolve with tools what tools can. Put a draft to judge in the option preview; if one option in a question has a preview, give every option one.
- **Ask as results land:** When several background agents run, put the questions for each finished one to me right away; don't hold them until the whole batch is done.
- **Handoffs where I see them:** never leave a handoff or follow-up note in a git-ignored folder such as `.claude/`, because I never open those. Work follow-ups go on my work Backlog.md board (the work rules say where); everything else (personal, this Mac, a migration) goes on my home board in `~/backlog` (`backlog task create … --plain`, run from `~`). My terminal and every Claude session show these and every repo board under `~/Developer` when they start.
- **Show the remaining steps unasked:** In a step-by-step walkthrough (a checklist, a setup, a migration), end every turn that finishes, changes or adds a step with the updated list of remaining steps, grouped by who does it and what it waits on. Never wait for me to ask for it.
- **Pseudocode for code changes:** Whenever proposing a code change or asking me to pick between code options, first show short pseudocode in the code's language, one per option, limited to the lines that differ (with today's code when that helps). When asking through the prompt, put it in the option preview.
- [Ask skill name + location first](~/.agents/memory/feedback-ask-skill-name-and-location.md) — before the first file, ask name, scope and home (public skills repo, team plugin, a repo's own skills, private config repo) in one question
- [Edit skills in the source repo](~/.agents/memory/feedback-edit-skills-in-source-repo.md) — edit the source clone, never an installed copy (~/.agents/skills, plugin cache); a directory marketplace runs live from its clone, so check readFromFolder before calling a plugin stale; installed copies update only through dotagents, after moving any hand-edits back to the source
- **No private-project refs in public skills:** In public skill repos (beautifoo/skills) and other public artifacts, never name specific projects, repos, PRs or tickets; use placeholders (`<workspace>/<repo>`, `<ticket>`) and describe mechanisms generically. Private skill sources may name their project.

### Feedback — Frontend / UI

- **Frontend look comes from the skill:** Before you design or restyle a UI, load the `frontend-design` skill. A repo's design system wins over it.
- **Every visual choice gets a rendered comparison:** Before asking me any design or visual decision, render each option with real content side by side (plus the current version, if any) and open it; never ask from text or ASCII previews alone. Ask once per session before the first browser open; re-render after each round that changes the look.

### Feedback — Framework / library patterns

- **Time event attributes in ms:** Send every time or duration attribute on analytics/telemetry events in integer milliseconds, named `<thing>Ms` (`<thing>_ms` on the wire), even when the source is seconds; never mix units in one event; convert at the edge and round in the emit layer.

### Reference

- [Git signing setup](~/.agents/memory/reference-git-signing-setup.md) — two GPG identities picked by directory (personal key by default, work key via includeIf on the work folders); ~/.config/git links into dotconfigs, identity only in gitignored config-local/config-work; never sign with the encryption subkey
- [Agent config record](~/.agents/memory/project-dotclaude-placeholder-filter.md) — ~/.claude links into the private config repo (bin/doctor --fix); gitleaks guards work terms (never print its rules); commit messages naming hook-bypass flags go through `-F <file>`; needs CLI 2.1.277+ for global instructions
- **Claude Code's Bash tool runs zsh:** an unquoted `$var` does not word-split, so pass lists as arrays (`"${arr[@]}"`); `$ref:path` applies zsh modifiers and can fail silently (`git show $b:path` printed the commit patch, not the file), so write `"${ref}:path"`.
- **Subagents start in my checkout:** a subagent's cwd is the session's primary directory, even when told to work in a clone. In each agent prompt, require `cd <clone>` in every shell call and absolute scratchpad paths for every output file (`curl -o`, `--output-file`, logs); afterwards check `git status --short` in my checkout for strays.
- **Split workflows into short stages:** One stage per multi-agent workflow launch, a handful of narrow agents each; cut wherever a result could change the next step (after review, after repair, before any history rewrite or live-config change) and report between stages, never one long chained run.
- **Always sign commits:** Every pushed commit must be GPG-signed. Prefer plain `git commit`; with plumbing (`git commit-tree`, scripted rebases) pass `-S` and check `git log --format=%G? -1 <sha>` prints `G` before pushing. API/MCP commits are signed by the host, not my key: say so when picking that route.
- [Commit config changes right away](~/.agents/memory/feedback-commit-dotclaude-after-changes.md) — edit agent config and memory in the private config repo itself (also when an in-app save is refused); commit each change at once (notes in dotclaude, AGENTS.md in dotconfigs), on the current branch, one per commit, repo subject style
