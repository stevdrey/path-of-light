# Issue #21 acceptance decision and deferred hardware validation

Date: 2026-11-27. Source: the user's explicit instruction in the implementation chat to create the PR with available evidence, document that two-controller validation is pending, and allow issue #21 to close without that unavailable test blocking it.

## Accepted issue boundary

The user approved the setup/practice-room implementation rather than campaign co-op. Synthetic input/physics checks exercise keyboard + controller and two distinct controllers. The user's [keyboard + controller report](2026-11-27-user-report.md) adds identifiable players and correct, independent movement, without an exact build or device specification.

The user now accepts this evidence for the prototype issue and authorizes a PR that closes #21 when merged. Physical validation with **two controllers remains pending and is non-blocking for issue #21** because the user does not have two controllers. This is an explicit acceptance adjustment, not a passing test result. Earlier reports that treated missing hardware as an issue-closure blocker are historical assessments before this decision.

No controller model, OS, tested scene, engine/export version, build identity, additional gameplay observation or compatibility claim is inferred from this decision. Campaign co-op, target-device/release validation and broader human evaluation keep their existing boundaries.

## Pending follow-up when two physical controllers are available

- [ ] Identify both controller models, connection types and mappings; record OS, engine/export version and the exact tested commit or source manifest.
- [ ] Open **PRÁCTICA · DOS JUGADORES** and join both controllers. Confirm that each owns exactly one distinguishable player; reject duplicate and third-device claims.
- [ ] Exercise opposing and simultaneous motion, jumps, crouch and ladder use; verify independent input and equal movement.
- [ ] Cross the players to check pass-through while world collision stays active.
- [ ] Leave and rejoin each slot; disconnect/reconnect while holding movement or jump; verify explicit rejoin and neutral input without affecting the other owner.
- [ ] Lose/regain application focus while moving and climbing; verify neutral input and resumed ladder use.
- [ ] Return to the menu, confirm solo play and saved campaign facts, and attach observations/failures to the input evidence.

Track this checklist in [E04-01's deferred follow-up](../../../backlog/issues/E04-01.md#closure-decision-and-deferred-hardware-follow-up). Leave it unchecked until physical observations exist. Completion of this follow-up is not a prerequisite for merging the issue #21 PR or closing that issue under the user's decision.
