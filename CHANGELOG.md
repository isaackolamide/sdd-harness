# Changelog

All notable changes to sdd-harness are recorded here, newest first.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the
project uses [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

Every version bump adds a section here in the same commit. `plugin.json` is a symlink
to `.claude-plugin/plugin.json`, whose version must match the top heading;
`scripts/check-version.sh` enforces both (see CLAUDE.md).

## [2.14.0] - 2026-12-13

### Added
- `sdd-plan-feature`: the `plan.md` template has an `implementationBranch` frontmatter
  field, left blank at plan time. `/sdd-implement-plan` fills it in.

### Changed
- `sdd-implement-plan` Step 1: no longer creates a new branch on every run. The first
  run creates one and records it in `plan.md` as `implementationBranch`. A re-run, such
  as the fix phase `/sdd-verify-feature` appends, reuses it when the current branch
  matches. If the recorded branch exists but you are on another one, it stops and asks
  rather than switching. A recorded value of `main`, `master`, the default branch or
  `targetBaseBranch` is rejected, and a branch that no longer exists is replaced.
  Each verify-and-fix round no longer leaves an extra branch behind.
- `sdd-workflow.md`: rewritten for the current seven-step flow, with an at-a-glance
  table, the rules that apply across steps, and per-step input, actions and outputs.
- README: the branch isolation note describes the recorded `implementationBranch`.

### Fixed
- `sdd-implement-parallel-plans` Step 1: after creating each worktree branch, the
  controller now records it as `implementationBranch` in that worktree's `plan.md` and
  commits it there. Previously the field stayed blank, so each subagent's
  `/sdd-implement-plan` Step 1 created a second branch inside the worktree, or failed
  when the inferred name matched the existing one.

### Removed
- `image.png`: the old workflow flowchart image, which nothing linked to. The README's
  Mermaid diagram replaces it.

## [2.13.0] - 2026-12-06

### Added
- `CHANGELOG.md`, filled in for 2.4.0 to 2.13.0 from git history.
- `scripts/check-version.sh`: fails when `plugin.json` stops pointing at
  `.claude-plugin/plugin.json`, or when the newest changelog section is not the
  current version. `.githooks/pre-commit` runs it against the index.
- CLAUDE.md: a Versioning section with the changelog rule and the one-time hook setup.

### Fixed
- `sdd-verify-feature`: the validation subagent now receives `plan.md` as the task
  list for the TDD-evidence check only. It no longer opens it from disk or drifts
  into reviewing plan-task completion outside `validation.md`.
- `sdd-verify-feature`: the validation report is one line per `validation.md` item,
  with no extra sections.
- `sdd-verify-feature` Step 3.2: removed the false "cannot do this check" claim; it is
  the merge-gate re-check on committed files.

## [2.12.0] - 2026-12-03

### Added
- `sdd-constitution`: the tech-stack template has a "Test Style: Classical" section:
  assert returned values or collaborator state, and use call assertions only when the
  criterion names the call.
- `sdd-constitution` upgrade mode: a migration for existing constitutions.
- `testing-patterns` reference: classical test style guidance.

### Changed
- `sdd-constitution`: "Mock Boundaries" is now "Test Doubles" (fakes/stubs in unit
  tests, real dependencies in integration tests).
- `sdd-implement-plan`: ends with a hand-off to `/sdd-verify-feature` instead of
  offering merge/push/PR options. The final message lists changes per task, the
  checkpoint result, unfixed review findings and rulings made, with the exact verify
  command last.

## [2.11.0] - 2026-11-22

### Added
- "Recommended model & effort" notes in `sdd-task`, `sdd-prd`, `sdd-write-spec`,
  `sdd-plan-feature`, `sdd-implement-plan` and `sdd-verify-feature`, plus a summary
  table in the README.
- `sdd-constitution` upgrade mode: "update / upgrade / sync to the current templates"
  brings an existing constitution up to date through a versioned migration ledger,
  with cited value sources, a conflict scan and an approval gate.
- `sdd-constitution`: the tech-stack template has a Test Speed Budget section
  (limits for the unit suite, a single test and the integration suite).

### Changed
- `sdd-plan-feature`: each acceptance criterion has exactly one owning task, at the
  lowest layer that can observe it. Docs-only tasks use a `Done when:` checklist
  instead of Given/When/Then.
- `sdd-constitution`: Coverage Floor (the measured value, CI fails only on a drop)
  replaces the "Unit: 80%+" Coverage Target.
- `testing-patterns` reference: new anti-patterns for cross-layer duplicates,
  source-tree scan tests, and one test per input value.
- The router sends an outdated constitution to `sdd-constitution`.

## [2.10.0] - 2026-11-15

### Added
- `sdd-harness-101`: a read-only guided tour for new users (~12 min, 15 max) with
  one running example, a path fork, FAQ, an optional quiz and a first-steps checklist.
  It never invokes real skills or writes files.
- A main-branch guard in `sdd-constitution`, `sdd-task`, `sdd-prd`, `sdd-write-spec`
  and `sdd-plan-feature`. Each skill stops on the default branch and suggests
  creating a branch.
- `sdd-task`: offers `agent-skills:idea-refine` when the seed is a rough idea.
- `sdd-write-spec`: when a new screen has no settled look, it drafts 2–3 visual
  directions with `frontend-design` and records the user's choice in the spec.
  `sdd-plan-feature` extends that direction instead of inventing a new one.

### Changed
- `sdd-verify-feature`: findings report reference updated.

## [2.9.0] - 2026-11-10

### Added
- `sdd-verify-feature`: a `Debt` route for accepted risk, written to a verify-owned
  `sdd-specs/tech-debt.md` (created on first use). It is barred for failing tests and
  unmet ACs, and needs a typed acceptance for Critical security findings.
- Tech debt is read where it matters: `sdd-verify-feature`, `sdd-task`,
  `sdd-plan-feature` and brownfield `sdd-constitution` (opt-in) all consult the ledger.

### Changed
- `sdd-verify-feature`: the Findings Report spec moved to
  `references/findings-report.md`, with no behaviour change.

## [2.8.0] - 2026-11-10

### Added
- `sdd-prd`: the PRD template has a Handoff Notes section. `sdd-write-spec` turns its
  open questions into gap-check questions.

### Changed
- `sdd-write-spec`: carries the full PRD into the spec (Acceptance Criteria,
  Must/Should Have, Risks & Dependencies, Journeys). Facts nobody can answer are
  recorded as Unverified instead of assumed.

### Fixed
- `sdd-prd`: resolved step conflicts and interview gaps. Task Reference is `None`
  without a seeding task file; Error Path, Boundary and Why Now are interview topics;
  the interview has an explicit exit condition.

### Removed
- `sdd-prd`: the brainstorming-approaches step, which duplicated `sdd-write-spec`.

## [2.7.0] - 2026-11-08

### Changed
- `sdd-write-spec`: brainstorming runs in the main agent; PRD seeds get a gap check
  instead of a full interview re-run, followed by a spec-reviewer subagent and a user
  review gate.
- `sdd-plan-feature`: a single trigger table with advisors running as parallel
  subagents; may edit the structure of mission/tech-stack/roadmap after the approval
  gate; commits the plan before handing off.
- `sdd-verify-feature`: owns `requirements.md`, `validation.md` and `roadmap.md`;
  adds a Findings Report with a triage table, routes (`Now`, `Spec + Plan`, `Human`)
  and recommendations; appends `## Phase N: Fixes` under `## Additional Fixes`.
- Manual checks are plain bullets under `## Manual Checks` and never gate verify.
- The `frontend-design` plugin is a documented prerequisite again.

### Removed
- `.github/copilot-instructions.md` and the clean-architecture-ddd reference.
- The `COPILOT_CLI` check in `hooks/session-start`.

## [2.6.0] - 2026-10-08

### Added
- `sdd-task`: scopes roadmap milestones into right-sized task files before
  `sdd-prd`, splitting oversized work.
- `sdd-prd`: accepts task file seeds, with Task Reference and Acceptance Criteria.
- TDD evidence: a `TDD:` line per plan task, `tdd-evidence.md` committed by
  `sdd-implement-plan`, and a pre-merge evidence coverage check in `sdd-verify-feature`.
- `sdd-write-spec`: asks before drawing a flow diagram (detail level, Mermaid or
  Excalidraw) and links the spec on the existing task milestone bullet.

### Removed
- Figma support and `frontend-design` references across skills and docs.

## [2.5.0] - 2026-09-14

> 2.4.41 (2026-07-26) removed the Claude references and switched install steps to
> Antigravity only. It was reverted before release, and only the root `plugin.json`
> carried that number.

### Changed
- Restored Claude Code support after the 2.4.41 revert.

## [2.4.40] - 2026-07-20

### Fixed
- `sdd-verify-feature`: the security audit consent gate cannot be skipped.
- Both plugin manifests report the same version again.

## [2.4.39] - 2026-07-17

### Changed
- `sdd-write-spec`: flow diagram format requirements.

## [2.4.38] - 2026-07-17

### Added
- `sdd-verify-feature`: an optional `security-auditor` subagent in the verification
  gate, run only with the user's consent.

### Changed
- `sdd-verify-feature`: each subagent is seeded only with the files it needs.

## [2.4.37] - 2026-07-17

### Changed
- `sdd-plan-feature`: templates and constraints for acceptance criteria, risks and
  open questions.

## [2.4.36] - 2026-07-17

### Added
- `sdd-plan-feature`: a conditional API & Interface Design section in the
  `requirements.md` template.

## [2.4.35] - 2026-07-16

### Changed
- `sdd-write-spec` and `sdd-plan-feature`: workflow refinements.

## [2.4.34] - 2026-07-16

### Fixed
- `sdd-write-spec`: flow diagram drafting is enforced in Step 5.

## [2.4.33] - 2026-07-16

### Added
- `sdd-write-spec`: optional flow diagram generation, with user consent.

## [2.4.32] - 2026-07-15

> 2.4.31 was never set in a manifest; the version went from 2.4.30 to 2.4.32.

### Changed
- `sdd-verify-feature`: explicitly validates every checklist section.

### Removed
- The PR Checklist from the validation template and the verify skill.
- Explicit code review checkboxes and branch-review steps from the plan template and
  `sdd-implement-plan`.

## [2.4.30] - 2026-07-15

### Changed
- `sdd-implement-plan`: refined commit logic.

## [2.4.29] - 2026-07-15

### Changed
- `sdd-plan-feature`: trimmed the `requirements.md` template.

## [2.4.28] - 2026-07-15

### Removed
- `sdd-plan-feature`: the redundant Minimum Viable Fields Check.

## [2.4.27] - 2026-07-15

### Removed
- `sdd-plan-feature`: the interview-me subagent.

## [2.4.26] - 2026-07-15

### Changed
- `sdd-plan-feature`: rewritten as a positive recipe, with adjusted red flags.

## [2.4.25] - 2026-07-15

### Changed
- `sdd-constitution`: Key Points became a Common Rationalizations and Red Flags table.

## [2.4.24] - 2026-07-15

### Changed
- `sdd-constitution`: Pre-Steps renumbered as standard sequential Steps.

## [2.4.23] - 2026-07-15

### Changed
- `sdd-constitution`: rewritten as a positive recipe.

## [2.4.22] - 2026-07-15

### Changed
- `sdd-write-spec` and `sdd-prd`: rewritten as positive recipes; the PRD template
  was expanded.

## [2.4.21] - 2026-07-14

### Changed
- `sdd-plan-feature`: skill and templates enforce structural constraints.

## [2.4.20] - 2026-07-13

### Changed
- `sdd-implement-plan`: further subagent dispatch refinements.

## [2.4.19] - 2026-07-13

### Changed
- `sdd-implement-plan`: skill dispatch is mandatory.

## [2.4.18] - 2026-07-13

### Fixed
- `sdd-implement-plan`: enforces structural subagent dispatch.

## [2.4.17] - 2026-07-13

### Changed
- `sdd-implement-plan`: follows the REQUIRED SUB-SKILL convention.

## [2.4.16] - 2026-07-13

### Fixed
- `sdd-implement-plan` and `sdd-plan-feature`: skill logic fixes.

## [2.4.15] - 2026-07-13

### Changed
- `sdd-plan-feature` and `sdd-write-spec`: refined skills and a trimmed feature-spec
  template.

## [2.4.14] - 2026-07-12

### Added
- `sdd-plan-feature`: sets `targetBaseBranch` in the `plan.md` frontmatter to the
  current git branch.

## [2.4.13] - 2026-07-12

### Changed
- "Code Quality Review" phase renamed to "Code Quality Review Fixes".

## [2.4.12] - 2026-07-12

### Changed
- `sdd-verify-feature` and `sdd-implement-plan`: fix tasks and checkpoints aligned.

## [2.4.11] - 2026-07-12

### Changed
- Routing tree and README install instructions updated.

## [2.4.10] - 2026-07-12

### Removed
- The `frontend-design` dependency.

## [2.4.9] - 2026-07-12

### Changed
- "Design Reference" renamed to "UI Design Reference".

## [2.4.8] - 2026-07-11

### Added
- `sdd-implement-parallel-plans`: runs multiple independent plans concurrently in
  isolated git worktrees.
- `sdd-workflow.md`: the workflow steps in one document.

## [2.4.7] - 2026-07-10

### Changed
- `sdd-verify-feature`: restructured following the writing-skills guidelines.

## [2.4.6] - 2026-07-06

### Changed
- Figma design references flow through the spec, requirements and implementer brief.

## [2.4.5] - 2026-07-03

### Added
- A Figma design reference thread across the PRD, spec, plan and implement skills.

### Changed
- `sdd-implement-plan`: always creates a branch at Step 1.

## [2.4.4] - 2026-07-01

### Changed
- Remaining `harnesspowers` names renamed to `sdd-harness`.

## [2.4.3] - 2026-06-26

### Added
- `sdd-prd`: a discovery interview that writes a Product Requirements Document.
- The SDD workflow flowchart in the README.

## [2.4.2] - 2026-06-26

### Changed
- `sdd-write-spec`: acceptance criteria syntax in the feature-spec template.

## [2.4.1] - 2026-06-25

### Changed
- Install guide for Antigravity and GitHub Copilot.

## [2.4.0] - 2026-06-25

### Added
- First release as `sdd-harness`: the `using-sdd-harness` router, `sdd-constitution`,
  `sdd-write-spec`, `sdd-plan-feature`, `sdd-implement-plan`, `sdd-verify-feature`
  and `optimise-claude-md`.
