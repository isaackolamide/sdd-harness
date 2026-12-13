---
name: sdd-implement-plan
description: Use when executing an approved phase-structured feature plan within an SDD project.
metadata:
  type: implementation
  composesWith: [superpowers:subagent-driven-development]
---

# SDD Implementation Driver

> **Recommended model & effort:** Sonnet 5.5, medium effort. Your session is only the controller (dispatch prompts and bookkeeping). Subagents inherit the session model by default, so for security-sensitive or complex-migration slices, override the implementer to Opus 5.5 at high effort.

Execute a feature plan produced by `/sdd-plan-feature`. This skill wraps `superpowers:subagent-driven-development` to guarantee invocation of the right primitives.

**REQUIRED SUB-SKILL:** Use `superpowers:subagent-driven-development` to execute the implementation slices.

## Position in the SDD Trilogy

```
/sdd-constitution      → sdd-specs/mission.md, tech-stack.md, roadmap.md
/sdd-plan-feature      → sdd-specs/plans/YYYY-MM-DD-{feature}/plan.md, requirements.md, validation.md
/sdd-implement-plan    → commits per slice via subagents; developer self-review (4.1)
                         → hands off to /sdd-verify-feature
```

## Workflow

### Step 0: Locate Spec Directory
Confirm the target feature path with the user (infer from context or prompt to select from `sdd-specs/`).

### Step 1: Branch Resolution
**(Replaces primitive's use of superpowers:using-git-worktrees)** Resolve the implementation branch before touching any files. Read `implementationBranch` from the `plan.md` frontmatter, run `git branch --show-current`, and take the first row of this table that matches:

| `implementationBranch` in `plan.md` | Action |
|---|---|
| Absent or empty | **Create.** Prompt the user for a branch name (or infer one from the plan directory name) and run `git checkout -b <branch-name>`. Write the name into `implementationBranch` in `plan.md`, then commit that one-line change as `chore: record implementation branch`. |
| Equals `main`, `master`, the repo default branch, or `targetBaseBranch` | **Bad value.** Tell the user, then follow the Create row and overwrite the field. Never implement there. |
| Equals the current branch | **Reuse.** Make no new branch and continue. This is the re-run after `/sdd-verify-feature` appended a fix phase. |
| Names a branch that exists locally, but you are on another branch | **STOP and ask** the user whether to switch to it. Never switch on your own and never create a second branch. |
| Names a branch that does not exist locally | **Stale** (for example merged and deleted). Tell the user, follow the Create row and overwrite the field. |

### Step 2: Read Input Files
Read the following two files before touching code:
- `plan.md` (task list & checkboxes)
- `requirements.md` (scope & design constraints)

*(Do not read or pass `validation.md` or `roadmap.md` — they are strictly reserved for the verification phase.)*

### Step 2.5: Load Sub-Skill (MANDATORY GATE)

**MANDATORY:** Invoke `superpowers:subagent-driven-development` via the Skill tool before starting the slice loop. Do not proceed to Step 3 until the skill is loaded. That primitive closes by invoking `superpowers:finishing-a-development-branch`; this skill replaces that closing with the Step 4 hand-off.

### Step 3: Slice Execution Loop
Loop through each unchecked task in `plan.md` in order:

3.1. **CLASSIFY**: Match the task title, scope description, and filenames against keywords to identify required **domain** skill instructions. Classification determines *which* domain skill to pass to the subagent — it does NOT determine *whether* to use a subagent. All tasks require a subagent regardless of classification outcome.
- `frontend`, `UI`, `component`, `page`, `layout`, `design`, `style` → Instruct implementation/use of `agent-skills:frontend-ui-engineering`. If `requirements.md` has a `Design Direction` section, also instruct `frontend-design:frontend-design` and pass that section.
- `API`, `endpoint`, `schema`, `interface`, `contract`, `route` → Instruct implementation/use of `agent-skills:api-and-interface-design`. (If making a significant architectural design choice, write an ADR at the controller level using `agent-skills:documentation-and-adrs` first, then pass the ADR path).
- *Ambiguous cases*: Default to no domain skill. Match keywords only against task title, scope description, and filenames.

3.2. **ANNOUNCE**: Print:
`Starting slice N of M: [task name from plan.md]`
Show any scope constraints from `requirements.md` relevant to this slice.

3.3. **DISPATCH IMPLEMENTER**:
**REQUIREMENT:** You are the controller. You must NOT write implementation code. You must output a dispatch prompt for the implementer subagent, following the lifecycle defined in `superpowers:subagent-driven-development`.

**OUTPUT RECIPE:** For every task, you MUST output a dispatch prompt formatted exactly with these required fields (alongside the generated brief file). Every field is required; use `N/A` only where the instruction explicitly permits it.

| Field | Content |
|---|---|
| Slice type | `"This is a [frontend/API/general] slice. Invoke [domain skill names] before coding."` |
| Interface contract | Task's `Interfaces` line from `plan.md` (or `"N/A"` if the task has no interfaces line or is a validation/quality review task) — what this slice must produce (function name + type) and what it may consume from prior tasks. This is the contract to honour; do not invent different names or signatures. |
| Spec constraints | Relevant constraints from `requirements.md` scoped to this slice only |
| ADR reference | ADR path if written for this slice; else `N/A` |
| Commit scope | `"Commit implementation and test files only — do not touch plan.md, tdd-evidence.md, validation.md, roadmap.md, mission.md, or tech-stack.md"` |

3.4. **SDD ADDITIONS — task reviewer dispatch**: Fill the `[GLOBAL_CONSTRAINTS]` placeholder with the path to `requirements.md`, the exact **Acceptance Criteria** and **Verification** text copied from the current task slice (for a `TDD: N/A` task, its **Done when** list instead), and — if the task's `TDD:` field is `required` — this line verbatim:
   `TDD evidence gate: this task is TDD: required. The implementer's report must contain RED (command, failing output, why the failure was expected) and GREEN (command, passing output). If either is missing, report it under Spec Compliance as ❌ Missing and set Task quality to Needs fixes.`

3.5. **SDD ADDITIONS — fix subagent dispatch**: If a fix subagent is required, pass it the exact same **Interface contract**, **Spec constraints**, and **Commit scope** fields that the implementer received. Fixers must adhere to the same constraints to prevent breaking contracts while fixing bugs.

3.6. **LEDGER & COMMIT**: Once the task review passes:
   1. Update the progress ledger (`.superpowers/sdd/progress.md`).
   2. Tick the task's checklist checkbox `- [ ] Task Completed` → `- [x] Task Completed` in `plan.md`.
   3. **SDD ADDITION — TDD evidence**: Append the task's entry to `sdd-specs/plans/[feature-dir]/tdd-evidence.md` (create it with heading `# TDD Evidence: [feature]` if absent). Copy from the **TDD Evidence** section of the implementer's report file: commands verbatim, output condensed to the decisive lines. The report file is git-ignored scratch — this entry is the only committed record that RED preceded GREEN. Entry shape:
      ```
      ## Task N.M: [name] — TDD: required
      - RED: `<command>` → <decisive failing line(s)>. Expected because: <reason from report>
      - GREEN: `<command>` → <decisive passing line(s)>
      ```
      For a `TDD: N/A — <reason>` task, write the heading with its N/A reason and no RED/GREEN lines. If the report of a `TDD: required` task lacks RED or GREEN, do not tick: treat it as a failed review and dispatch a fix subagent to produce the missing evidence.
   4. Stage `plan.md` and `tdd-evidence.md` together and commit as one bookkeeping commit (e.g., `git add sdd-specs/plans/[feature-dir]/plan.md sdd-specs/plans/[feature-dir]/tdd-evidence.md && git commit -m "✓ Task [N] Complete"`).

3.7. **CHECKPOINT**: At the end of a phase (including fix phases under `## Additional Fixes`):
- Run the `Verification:` command from the corresponding checkpoint block (`### Checkpoint — Phase N`) in `plan.md`.
- If it passes: tick the checkpoint checkbox in `plan.md`, then run:
  `git add sdd-specs/plans/[feature-dir]/plan.md && git commit -m "✓ Checkpoint — [Section Name]"`
- If it fails: halt implementation and ask the user. Do not proceed until resolved.

---

### Step 4: Bookkeeping & Hand-off
Once all tasks and phases are complete:
1. **Commit**: Stage and commit all changes in this branch.
2. **Handoff**: Print:
   > "✓ Implementation and initial developer review complete at `sdd-specs/plans/YYYY-MM-DD-{feature-name}/`. Next Step: Run `/sdd-verify-feature sdd-specs/plans/YYYY-MM-DD-{feature-name}/`."
3. **STOP.** **(Replaces primitive's closing `Use superpowers:finishing-a-development-branch`.)** Your final message has these parts, in order: what changed (one line per task, plus the fix wave); the checkpoint result; the final review's findings left unfixed; the primitive's `Rulings I made` list (if the ledger holds any `Ruling:` lines); then the hand-off line, which is the last thing you output. Do not invoke `superpowers:finishing-a-development-branch`, and do not present merge, PR, keep, or discard options. `/sdd-verify-feature` invokes it at its Step 4, after its audits. Everything in the primitive before that closing line (final review, fix wave, `Ruling:` list, workspace cleanup) still runs as written.

---

## Key Rules

* **Violating the letter of the rules is violating the spirit of the rules.**
* **Branch Isolation**: Implement only on the branch `implementationBranch` records. Step 1 creates it on the first run and reuses it on re-runs, when its name equals the current branch. Never implement on any other existing branch — including `main`, shared branches, or prior feature branches.
* **Subagent Isolation**: Never write implementation code in the controller session. Always dispatch a subagent for each slice as required by `superpowers:subagent-driven-development`.
* **Full Subagent Lifecycle**: You MUST execute the complete `superpowers:subagent-driven-development` lifecycle for every task. This includes the task reviewer phase, and if a bug is found, you MUST dispatch a fixer subagent. Never bypass the fixer subagent by fixing issues directly in the controller.
* **Spec First**: Always read `plan.md` and `requirements.md` before touching code.
* **Strict Boundary**: Never read or modify `validation.md` or `roadmap.md` during implementation, and never create or modify `requirements.md` (you read it, you do not edit it). `/sdd-plan-feature` creates `requirements.md` and `validation.md`; all three files are then owned by `/sdd-verify-feature`. `roadmap.md` checkbox ticking is verify-only; any structural roadmap edits were made by `/sdd-plan-feature` at plan time. Never modify `mission.md` or `tech-stack.md` either; `/sdd-plan-feature` already updated them at plan time.
* **Contract Adherence**: Implement signatures exactly as specified in the task's `Interfaces` line.
* **Checkpoints**: Never skip verification commands or checkpoints.
* **Task Ordering**: Do not commit code for a task if any preceding task in `plan.md` remains unchecked.

---

## Bulletproofing

### Red Flags (STOP and Start Over)
- You created or modified `requirements.md`, or modified or checked off items in `validation.md` or `roadmap.md`.
- You are writing implementation code directly in the controller session instead of dispatching a subagent.
- You rationalized that text, config, or Bazel files don't require a subagent.
- You are fixing a bug found by the task reviewer directly in the controller session instead of dispatching a fixer subagent.
- You skipped invoking `superpowers:subagent-driven-development` for a task because you assumed you remembered the flow.
- You are about to invoke `superpowers:finishing-a-development-branch`, or to offer merge/PR/discard options, after the Step 4 hand-off message.
- You have made 3 consecutive debugging loops on a task and are about to attempt a 4th minor patch.
- You are batching `plan.md` checkbox updates instead of committing them immediately after each task.
- You are modifying files on `main` or another shared branch.
- You skipped `git checkout -b` while `implementationBranch` was absent, or did not equal the current branch, because you thought the current branch was already suitable.
- `implementationBranch` named an existing branch and you created a second branch, or switched branches without asking.
- You ticked a task without appending its entry to `tdd-evidence.md`.
- You wrote RED or GREEN content the implementer's report does not contain.

### Common Rationalizations

| Excuse | Reality / Action |
|--------|------------------|
| "It's a small change, I can just write the code here instead of dispatching a subagent." | **Controller pollution.** The controller session must remain isolated to orchestrate the plan. Always dispatch a subagent for implementation. |
| "It's just a config change / pure text / no TypeScript code." | **Controller pollution.** Subagents must be used for ALL implementation tasks, including config files, Bazel BUILD files, JSON, markdown, or tiny text changes. |
| "I've already used `subagent-driven-development` for previous tasks, I don't need to invoke it again." | **Process drift.** You MUST use the skill for EVERY task to ensure all steps (including reviewer and fixer loops) are strictly executed. |
| "The task reviewer found a tiny issue, I'll just fix it in the controller session instead of dispatching a fixer subagent." | **Controller pollution.** The controller cannot write or fix code. You MUST dispatch a fixer subagent as mandated by `superpowers:subagent-driven-development`. |
| "The 4th patch will definitely fix it, it's just a small typo." | **Option B Rollback applies.** Run `git reset --hard <BASE_COMMIT>` (the commit before the task started) to discard the subagent's commits and changes. Break the task down in `plan.md`, commit the plan, and restart from a fresh slate. |
| "I'll tick the checkbox in `plan.md` but wait until the end of the phase to commit it." | **Progress loss risk.** You MUST commit `plan.md` immediately after ticking the checkbox to ensure durable progress tracking. |
| "I don't need to read `requirements.md` because I already know the task scope." | **Context loss risk.** Requirements contain critical design constraints. Read both spec files before coding. |
| "I completed the validation step for this task, so I'll check it off in `validation.md`." | **Process violation.** `validation.md` is exclusively for the verification phase. Do not touch it during implementation. |
| "I finished the feature, I'll update `roadmap.md`." | **Process violation.** `roadmap.md` is exclusively updated by `/sdd-verify-feature`. |
| "The evidence is in the implementer's report, that's enough." | **Evidence loss.** Reports live in git-ignored `.superpowers/sdd/` and never reach the branch. `/sdd-verify-feature` reads only `tdd-evidence.md`. |
| "The primitive's flow ends with `finishing-a-development-branch` and this skill doesn't say to skip it, so I'll follow the primitive." | **Step 4 is the override.** This skill's closing step replaces the primitive's. Print the hand-off and stop; `/sdd-verify-feature` owns branch integration. |
| "I'm already on a feature branch, so I don't need to create a new one." | **Only an exact match skips creation.** Skip it when `implementationBranch` in `plan.md` equals the current branch. "Some feature branch" is not a match. Follow the Step 1 table. |
| "The fix phase is small, a fresh branch keeps it clean." | **One plan, one branch.** `/sdd-verify-feature` merges only the recorded branch, so a second branch strands the fix commits. Reuse it. |
| "The recorded branch exists, I'll just `git switch` to it and save the user a question." | **Ask.** Switching moves the user's working tree without consent. Stop and ask. |
