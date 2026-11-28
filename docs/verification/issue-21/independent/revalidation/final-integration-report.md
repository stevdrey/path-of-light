# Independent revalidation: issue #21 / E04-01

Date: 2026-11-15. **Functional verdict: PASS** within the explicitly approved setup/practice-room scope and the reviewed synthetic Linux checks. **Overall acceptance: BLOCKED** by missing physical keyboard/controller and two-controller observations. No new concrete functional blockers were found. This is a separate verifier's assessment of the corrected exact candidate; it does not clear the hardware criterion or establish release readiness.

## Exact candidate

- Base/HEAD: `0e7e6dbbf78df8bea4f24bf95c0c5c6f0be535a9`.
- Corrected working-tree manifest: `198c3bd18dc7b28853fb93608d432f6ee0bedcae1d7ee50804d106a6084773f4`.
- All 440 tracked/nonignored untracked source file hashes were independently recomputed before review and matched `docs/verification/issue-21/results.json`. All were recomputed after checks and review: no changes, same aggregate. Generated `docs/verification/` evidence is excluded consistently with the candidate's manifest. See `candidate-validation.json` and this directory's `results.json`.
- Godot `4.8.beta3.official.c51ff06e8`, executable SHA-256 `746a2bc89508d07801fe9ba9bbeaad5be0c74e05f13867977b314f2457f42701`; Linux `7.3.3-300.fc45.x86_64`, glibc 2.44.
- Candidate source was not edited. Initial failed report, reproducer and logs remain unchanged in the parent directory. No external publication or merge occurred.

## Original finding resolved

The initial P2 focus/ladder finding is resolved on this manifest. The room now calls `clear_input_intent()` when neutralizing a device. That resets jump/climb intent and restores platform collision while retaining still-valid ladder overlaps. `reset_after_relocation()` continues to clear overlap registrations after a genuine relocation; its solo fall call site retains the original semantics.

The original retained independent reproducer was rerun unchanged with isolated XDG storage. It now exits 0: contact count remains 1 after focus loss, and fresh Up resumes `climbing=true` after the player has fallen back to the ladder base. The initial run on the previous candidate exited 1 with contacts 0 and failed climbing. See `focus-ladder.stdout.log`, `focus-ladder.stderr.log` and `focus-ladder-results.json` here; the unchanged script is `../focus-ladder-repro.gd`.

The corrected supplied integration additionally verifies immediate mid-ladder focus/resume with retained contacts and upward motion. It passed independently. Focus events and controller inputs were simulated inside the engine; an actual OS focus transition or physical controller event was not observed.

## Acceptance mapping

| Criterion | Result | Evidence and limits |
| --- | --- | --- |
| Distinct device ownership | PASS (synthetic/review) | Owned adapter filters keyboard and each joypad ID; duplicate, full and disconnected claims are rejected. Keyboard + pad and two distinct pad owners move independently under raw event dispatch. |
| Safe join and leave | PASS (synthetic/review) | Deferred joins/leaves; bounded safe spawn positions; independent leave/disconnect; explicit rejoin and fresh-room ownership. Focus resets held input/transients and now permits resumed ladder use. Physical hotplug/focus remains pending. |
| Equal abilities | PASS (synthetic/review) | Same shared character scene and movement/animation code; equal movement/jump parameters; independent jump, crouch and ladder behavior. Provisional identity markers remain explicitly documented. |
| No player collision | PASS (synthetic physics/review) | Mutual exceptions permit actual opposing traversal without blocking; world collision remains active. |
| Exercise keyboard + controller and two controllers | PASS for synthetic dispatch; BLOCKED for physical hardware | Both combinations pass the independent engine suite, using an explicit connection-inventory fixture. No physical keyboard + controller report has arrived; the user can perform that follow-up. Two-controller hardware is unavailable. This criterion remains open. |
| Record evidence, exact build and documentation | PASS | Complete manifest matched before and after review; engine/check identity and raw logs retained. ADR, GDD/README/backlog and evidence disclose scope, pending hardware/human/platform work and the initial failure/correction. This report supplies the required corrected-candidate verdict. |
| Preserve solo route and scope gate | PASS within focused checks/review | Solo jump assists, contextual interaction, menu navigation and two-level progression pass. Practice does not write campaign state. Campaign two-player camera, health/revival/assists and shared exits remain #22/#23; no campaign expansion or playable-slice gate approval is asserted. |

## Checks and review

```bash
python3 src/tests/run_player_setup_checks.py \
  --godot /opt/Godot/Godot_v4.8-beta3_linux.x86_64 \
  --output docs/verification/issue-21/independent/revalidation
git diff --check
```

All five checks passed independently: `player_setup`, `jump_assists`, `contextual_interaction`, `front_end_navigation`, `two_levels`. Whitespace validation passed. Per-check commands, isolated XDG roots, exit codes and log hashes are in `results.json`. The original independent focus/ladder reproducer also passed, with its command/environment in `focus-ladder-results.json`.

The full candidate was assessed using the initial source/call-site review plus verified identity of every unchanged file, reinspection of the owned input adapter and practice-room implementation, review of the four changed files since the initial candidate (movement, room, regression and evidence), and inspection of relocation callers. The initial review covered menu navigation, keyboard settings, controller strategies, shared character scene, ladder registration, tests, GDD, roadmap, backlog and ADR.

## Limits and remaining acceptance work

The MCP bridge was checked again and remains disconnected: server `2026.11.04`, port 9080 already in use. No live editor inspection occurred. Retained stderr includes unavailable GameMode/DBus and ObjectDB shutdown warnings; passing does not mean warning-free or leak-free.

No physical keyboard/controller or two-controller session, human visual/audio/controller/accessibility evaluation, target-device observation, exported build, Windows, macOS or browser check occurred. In particular, synthetic ownership events cannot prove production controller mappings or real hotplug/focus behavior. Required hardware evidence must identify device models, OS and exact tested build, actions and outcomes. Overall issue acceptance remains blocked until its required physical-device evidence is supplied or the user explicitly changes that criterion. This functional verdict applies only to the manifest above; later source changes require revalidation.
