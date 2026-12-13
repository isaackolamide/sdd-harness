# SDD Workflow Orchestration Steps

This document describes the Spec-Driven Development (SDD) workflow orchestrated by `sdd-harness` (v2.14.0): seven core steps in sequence, plus one optional step. Each step lists its **input seed**, what it **does**, and the **files it outputs**.

The skills in `skills/` are the source of truth. If this document and a skill disagree, the skill wins.

---

## At a glance

```
1 sdd-constitution → 2 sdd-task → 3 sdd-prd ────────────────────→ 4 sdd-write-spec
                                                                        │
        7 sdd-verify-feature ← 6 sdd-implement-plan ← (6b parallel) ← 5 sdd-plan-feature
```

| # | Skill | Input seed | Output files |
|---|---|---|---|
| 1 | `sdd-constitution` | Optional free-form brief; for an existing codebase, the code, README and git history | `sdd-specs/mission.md`, `tech-stack.md`, `roadmap.md` (+ optional `tech-debt.md`) |
| 2 | `sdd-task` | A roadmap milestone or rough idea | `sdd-specs/tasks/YYYY-MM-DD-<name>-task.md` (one or more); `roadmap.md` bullets |
| 3 | `sdd-prd` | A task file (or a rough idea) | `sdd-specs/prds/YYYY-MM-DD-<name>-prd.md` |
| 4 | `sdd-write-spec` | A PRD (or raw idea, or bug findings) | `sdd-specs/features/YYYY-MM-DD-<name>-spec.md`; `roadmap.md` link; optional `sdd-specs/diagrams/YYYY-MM-DD-<name>-flow.md` |
| 5 | `sdd-plan-feature` | A feature spec | `sdd-specs/plans/YYYY-MM-DD-<feature>/plan.md`, `requirements.md`, `validation.md`; optional ADR; additive constitution edits |
| 6 | `sdd-implement-plan` | A plan directory | Code and tests on a new branch; ticked `plan.md`; `tdd-evidence.md` |
| 6b | `sdd-implement-parallel-plans` *(optional)* | Two or more independent plan directories | One branch per plan, built in parallel worktrees |
| 7 | `sdd-verify-feature` | The plan directory and its branch | Findings report; updated `validation.md`, `requirements.md`, `roadmap.md`; optional `tech-debt.md`; merged branch |

## Rules that apply across steps

* **Branch Guard (Step 0).** `sdd-constitution`, `sdd-task`, `sdd-prd`, `sdd-write-spec` and `sdd-plan-feature` stop if the current branch is `main`, `master` or the repo default, and ask the user to branch out first. `sdd-implement-plan` creates its own branch on the first run, records it in `plan.md` as `implementationBranch`, and reuses it on later runs. `sdd-verify-feature` refuses to run on a shared base branch.
* **Confirmation gates.** Every file-writing step presents a restate or summary and needs an explicit "yes" before writing. "Sounds fine" or "whatever you think" is not a yes.
* **Constitution check.** `sdd-task`, `sdd-write-spec` stop and demand `/sdd-constitution` if any of `mission.md`, `tech-stack.md`, `roadmap.md` is missing. A feature that breaks a "Never Do" rule in `mission.md` is refused until the mission is updated by the user.
* **File ownership.** `plan.md` is written by `sdd-plan-feature` and ticked by `sdd-implement-plan`. `requirements.md`, `validation.md`, `roadmap.md` (ticking) and `tech-debt.md` belong to `sdd-verify-feature`; `sdd-implement-plan` must not read `validation.md` or `roadmap.md`, or edit any of them.
* **Paths.** Generated files refer to each other with `sdd-specs/...` relative paths, never absolute paths.
* **Recommended model per step.** Opus for `sdd-task`, `sdd-write-spec`, `sdd-plan-feature`, `sdd-verify-feature`; Sonnet for `sdd-prd`, `sdd-implement-plan`.

---

## 1. sdd-constitution (Project Foundation)

**Goal:** Establish the project's identity, technical rules and master plan. Runs once per repository (or initiative) before any feature is specified.

**Input seed:** Optional. Free-form text, a pasted requirements doc or bullet ideas. For an existing codebase the seed is the code itself: file layout, package files, README, tests and git history.

**What it does:**
* Checks for existing files first. All three present means it is done (or, on request, runs **upgrade mode** to migrate to the current templates). Some present means it asks whether to complete or start fresh.
* Asks whether a codebase exists. If yes, it analyses layout, docs and git history *before* asking questions, so brainstorming confirms evidence instead of starting blank. It may offer to seed `tech-debt.md` with concrete problems it found.
* Runs `superpowers:brainstorming`, then `agent-skills:interview-me` only for missing Who / Why / Success / Constraint.
* Asks where `sdd-specs/` should live, shows a restate, and writes after an explicit yes.

**Output files:**
* `sdd-specs/mission.md`: objective, boundaries (including "Never Do"), commands.
* `sdd-specs/tech-stack.md`: project structure, code style (a real snippet for existing code), testing strategy (coverage floor, test speed budget, test style).
* `sdd-specs/roadmap.md`: phases and milestones.
* `sdd-specs/tech-debt.md`: only if the user accepts the brownfield seed offer.

---

## 2. sdd-task (Task Scoping & Size Gatekeeper)

**Goal:** Turn a roadmap milestone or rough idea into right-sized task files before a PRD is written, so oversized work is split while it is still cheap.

**Input seed:** A roadmap milestone, or a rough idea. A rough idea with no milestone can be shaped first with `agent-skills:idea-refine`. Open rows in `tech-debt.md` that overlap the scope are offered for inclusion.

**What it does:**
* Verifies the constitution, locates or creates the milestone, and checks the seed against `mission.md`.
* Drafts Context, Expected Implementation and Out of Scope, interviewing only for gaps.
* **Size gatekeeper (mandatory every time):** splits into multiple descriptively named task files if the draft has more than one actor, workflow or independently shippable capability, cannot be stated without joining unrelated capabilities, or mixes failure modes. It splits without asking permission.
* Drafts Acceptance Criteria as Given/When/Then, with at least two scenarios each for Happy Path, Error Path and Boundary, then a task-specific Definition of Done.
* Shows the task(s) and any split rationale, writes after an explicit yes, commits, and prints the next command.

**Output files:**
* `sdd-specs/tasks/YYYY-MM-DD-<task-name>-task.md`, one per task.
* `sdd-specs/roadmap.md`: one milestone bullet per task file.

---

## 3. sdd-prd (Product Requirements Document)

**Goal:** Refine a task file or rough idea into a frozen product specification before any technical design.

**Input seed:** A task file from `sdd-task` (or a rough idea). A task file raises the starting confidence but never shortens the interview; its Open Questions are treated as real questions.

**What it does:**
* States a hypothesis of the intent with a confidence score.
* Runs the discovery interview through `agent-skills:interview-me`: exactly one question at a time, each with the agent's own guess attached. Covers target users, why now, prioritisation, behaviour and flow, constraints and non-goals, non-functional requirements, success metrics, and error and boundary behaviour. Stops at 90% confidence with every topic answered.
* Presents a restate (Outcome / User / Why now / Success / Constraint / Out of scope) and needs an unambiguous yes.
* Writes the PRD, including fresh Acceptance Criteria and Handoff Notes for the spec (decisions, implementation hints, open questions).

**Output file:** `sdd-specs/prds/YYYY-MM-DD-<feature-name>-prd.md`

---

## 4. sdd-write-spec (Feature Specification)

**Goal:** Translate the PRD into a technical feature specification aligned with the constitution.

**Input seed:** A PRD (the preferred seed), or raw ideas, notes or bug-fix findings.

**What it does:**
* **Intent:** with a PRD, runs a gap check (asks only about leftover TBDs, undecided Should/Could items and contradictions); otherwise runs `agent-skills:interview-me`. Needs an explicit yes on the six-line restate.
* **Constitution alignment:** refuses on a "Never Do" violation; flags "Ask First" items.
* **Design brainstorming:** runs `superpowers:brainstorming` in the main agent so the user can answer live. Every size ends in a spec file, never in code. Offers the Visual Companion whenever the feature involves a screen, layout, flow or component relationships.
* **Visual direction:** if the feature adds a new screen with no settled look, drafts 2-3 named directions with `frontend-design:frontend-design` and lets the user choose.
* **Review:** self-review, a reviewer subagent, then a user review gate.
* **Optional flow diagram:** asks whether to draw one, then the detail level (high-level, standard, detailed) and format (Mermaid or Excalidraw), and delegates it to a subagent.

**Output files:**
* `sdd-specs/features/YYYY-MM-DD-<feature-name>-spec.md`
* `sdd-specs/roadmap.md`: appends the spec link to the task's existing milestone bullet (or adds a new bullet when there is no task).
* `sdd-specs/diagrams/YYYY-MM-DD-<feature-name>-flow.md` (+ `.excalidraw`): only if requested. Never injected into the spec.

---

## 5. sdd-plan-feature (Technical Implementation Plan)

**Goal:** Turn the feature spec into a phase-structured plan with typed interface contracts and a measurable definition of done.

**Input seed:** A feature spec file (it asks which one if several exist).

**What it does:**
* Reads the constitution, then matches the spec against a trigger table (API, Security, Telemetry, Migration, CI/CD, Frontend, new visual surface, Architecture). The user confirms the matched rows, and advisor subagents run in parallel, each returning a section, tagged acceptance criteria and open questions.
* Uses `agent-skills:planning-and-task-breakdown` to decompose the work into phases and tasks. Each task has typed `Interfaces`, a `TDD:` line (`required`, or `N/A` with a reason) and exactly one owning task per acceptance criterion. Each phase ends in a checkpoint with a verification command.
* Drafts an ADR for significant architecture decisions, proposes additive edits to the constitution files, and checks `tech-debt.md` for open rows touching the same files.
* Presents a pre-write review summary and waits for approval, writes the files, then **commits the plan** so implementation starts from a clean tree.

**Output files** (in `sdd-specs/plans/YYYY-MM-DD-<feature-name>/`):
* `plan.md`: frontmatter (`feature`, `specFile`, `targetBaseBranch`, `implementationBranch`, `created`), phases, tasks and checkpoints.
* `requirements.md`: scope, decisions, binding constraints, risks, plus conditional sections (API, Security, Telemetry, Migration, CI/CD, UI constraints, Design Direction).
* `validation.md`: the measurable definition of done (acceptance criteria, binding constraints, test coverage, automation checks, manual-check notes).
* An ADR in `sdd-specs/docs/decisions/` when an architecture decision applies.

---

## 6. sdd-implement-plan (Slice Execution Loop)

**Goal:** Implement the plan slice by slice on an isolated branch with Test-Driven Development.

**Input seed:** A plan directory from `sdd-plan-feature`. It reads only `plan.md` and `requirements.md`; `validation.md` and `roadmap.md` are reserved for verification.

**What it does:**
* Creates a branch on the first run and records it as `implementationBranch`. Re-runs (for example fix phases from `sdd-verify-feature`) reuse it when you are on it, and stop and ask if you are on a different branch.
* Loads `superpowers:subagent-driven-development`. The session is only the controller and never writes implementation code.
* For each unchecked task, in order: classifies the task (UI tasks get `frontend-ui-engineering`, API tasks get `api-and-interface-design`), announces the slice, dispatches an implementer subagent with the task's interface contract and constraints, and dispatches a task reviewer. A failed review goes to a fixer subagent, never fixed in the controller. For `TDD: required` tasks the report must show a RED then a GREEN run.
* After each task passes: ticks the box in `plan.md`, appends the RED/GREEN record to `tdd-evidence.md`, and commits both in one bookkeeping commit.
* At each phase end, runs the checkpoint's verification command; a failure halts and asks the user.
* Finishes with a whole-branch developer review, then prints the hand-off to `/sdd-verify-feature`. It does **not** merge.

**Output files:**
* Implementation and test commits on the new branch.
* `plan.md` with tasks and checkpoints ticked.
* `sdd-specs/plans/<feature-dir>/tdd-evidence.md`: the committed proof that RED preceded GREEN.

---

## 6b. sdd-implement-parallel-plans (Optional: Parallel Implementation)

**Goal:** Run two or more independent plans at the same time without them colliding.

**Input seed:** Two or more independent plan directories that touch no shared state.

**What it does:**
* Creates one git worktree per plan under an ignored `.worktrees/` directory (avoids `index.lock` crashes and test pollution).
* Dispatches one subagent per worktree in parallel, each running `sdd-implement-plan` on its plan.
* Reviews the summaries, removes the worktrees (the branches remain), and hands off. Verification is run by the user **sequentially** on each branch, rebasing as needed. Expect rebase conflicts in `mission.md`, `tech-stack.md` and `roadmap.md`; keep both sides' additions.

**Output files:** One implementation branch per plan (same artifacts as step 6 for each).

---

## 7. sdd-verify-feature (Validation, Quality Gate & Merge)

**Goal:** Formally audit the implemented feature, record anything accepted, and integrate the branch.

**Input seed:** The plan directory and the feature branch.

**What it does:**
* **Parallel verification gate:** asks whether to include an optional security auditor, then dispatches subagents concurrently: a validation subagent (`test-engineer`) that checks every item in `validation.md` against the implementation and `tdd-evidence.md`, and a code quality subagent (`code-reviewer`) that reviews the full diff against `tech-stack.md`; plus `security-auditor` if approved.
* **Findings report:** merges duplicates and presents a triage table with severity, likelihood, effort, a verdict and a **route** per finding: `Now` (fixed in this session), `Plan` (new fix task), `Spec` (the spec or ADR was the stale side), `Debt` (accepted risk recorded in the ledger), or `Human`. The user decides each finding.
* **Applies decisions:** commits `Now` fixes after lint and tests pass, updates the verify-owned spec documents, records `Debt` rows in `tech-debt.md`, and appends a `## Phase N: Fixes` to `plan.md` for approved `Plan` findings. If fix tasks were added it stops, so the user runs `/sdd-implement-plan` on them and re-runs verification.
* **Completion:** ticks `validation.md`, then `plan.md` and the milestone in `roadmap.md`.
* **Programmatic merge gate:** every checkbox ticked, `tdd-evidence.md` has an entry for every task, a clean git tree, and passing build, lint and tests.
* **Integration:** states the target base branch and invokes `superpowers:finishing-a-development-branch` to merge or open a PR.

**Output files:**
* Findings report (presented in the session).
* Updated `validation.md`, `requirements.md`, `roadmap.md`, and `plan.md` (fix phase when needed).
* `sdd-specs/tech-debt.md` (created on the first accepted `Debt` finding): the one place accepted risk lives, with an `Open` and a `Resolved` table.

---

## After implementation: bugs found in manual testing

Run `/sdd-write-spec` with the bug report or findings as the seed, then `/sdd-plan-feature` and `/sdd-implement-plan` again. A new spec file is created and the roadmap gets a new milestone bullet.

## Helpers outside the numbered steps

* `using-sdd-harness`: the routing tree. Describe what you need and it names the right skill for the next step.
* `sdd-harness-101`: a read-only guided tour (about 12 minutes, 15 maximum) for new users. It never invokes real skills or writes files.
* `optimise-claude-md`: audits a `CLAUDE.md` or `AGENTS.md` for a minimal, high-signal file.
