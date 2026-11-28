# Issue #21 final independent integration verification

Date: 2026-11-27. Verdict: **PASS for the revised, user-accepted E04-01 setup/practice-room prototype scope.** No blocking implementation or documentation defect found. This verdict is not a physical-device test result, release approval or campaign co-op approval.

## Exact candidate and review boundary

- Base/main: `0e7e6dbbf78df8bea4f24bf95c0c5c6f0be535a9` (confirmed merge base).
- Candidate commit/HEAD: `4ceec4cf8feedafc15919a9ca671a9915212cfe6`.
- Candidate Git tree: `f9ba4c399327ca7ede24e6718d3d90d38b072465`.
- Source manifest: `e558978b3d4329d044628aba3e57b6c951c68d6d04cb895f3bb7cfe466841450`, covering 442 tracked files outside `docs/verification/`.
- All 442 hashes match the preparation manifest before and after review. The fresh check runner independently produced the same aggregate. There are no uncovered tracked non-evidence files, source edits or staged changes. See [before](manifest-before.json), [confirmation](manifest-confirmation.json) and [fresh checks](results.json).
- Generated/historical artifacts under `docs/verification/` are excluded consistently to avoid recursive manifests. The three pre-existing untracked issue-20 `.gd.uid` files were left untouched and excluded. The full candidate commit identifies committed evidence and acceptance documents.
- `results.json` uses its runner's `base_commit` field for the HEAD when invoked; its value here is the candidate commit, not the comparison base. The comparison base above is explicit.

I reviewed the complete base-to-candidate source/documentation diff, AGENTS.md, the independent-verification skill and relevant Godot guidance, GDD, roadmap, E04-01, ownership ADR, input evidence, human report, current scene/controller/movement implementation, call sites and tests. Candidate source was not edited. Only verifier evidence was added in this directory. No external publication, commit, push or merge was performed by this verifier.

## Accepted criteria

The explicit [2026-11-27 acceptance decision](../hardware/2026-11-27-acceptance-decision.md) accepts the available evidence for issue closure and keeps physical two-controller validation pending and non-blocking. The approved product scope is a menu-accessible setup/practice room; campaign integration remains #22/#23. The [user report](../hardware/2026-11-27-user-report.md) is limited to identifiable players and correct independent keyboard/controller movement with no device, scene, OS or exact build metadata. Its observations cannot be assigned to this candidate. Earlier BLOCKED reports predate the acceptance adjustment and are preserved unchanged.

| Criterion | Result for revised scope | Evidence |
| --- | --- | --- |
| Distinct device ownership | PASS | Raw-event keyboard + pad and two-pad checks; duplicate/full/disconnected rejection; production uses `Input.get_connected_joypads()`. Independent adapter checks reject foreign pads and keyboard input for a pad owner. |
| Safe join/leave | PASS | Scene-safe deferred joins/leaves, explicit rejoin, isolated disconnect, neutral fresh input and fresh room/menu return pass. Focus input clearing and ladder overlap preservation pass. |
| Equal abilities; no player collision | PASS | Both instantiate the same character/movement scene; physics parameter equality, simultaneous jumps, separate movement/crouch/climb and physical crossing pass. Mutual collision exceptions leave world collision active. |
| Both device combinations exercised | PASS at accepted synthetic/prototype level | Both combinations run through `Input.parse_input_event` with only connection inventory replaced. Limited user keyboard/controller report is documented separately. Physical two-controller validation is pending, not passed, and non-blocking by explicit decision. |
| Evidence/build/docs | PASS | Exact commit, before/after manifest, engine identity, platform, commands, isolated storage and log hashes retained. Backlog, ADR, README, GDD and input evidence consistently disclose scope and missing hardware evidence. |
| Solo/scope protection | PASS | Four existing solo regressions pass; practice has no campaign-progress writes, hazards, health, collectible or exit system. Practice state-isolation and return-to-solo-menu checks pass. No campaign co-op, optional-content gate or playable-slice expansion is introduced. |

## Fresh focused checks

Command:

```bash
python3 src/tests/run_player_setup_checks.py --godot /opt/Godot/Godot_v4.8-beta3_linux.x86_64 --output docs/verification/issue-21/pr-candidate
git diff --check 0e7e6dbbf78df8bea4f24bf95c0c5c6f0be535a9 4ceec4cf8feedafc15919a9ca671a9915212cfe6
```

Engine: `4.8.beta3.official.c51ff06e8` on Linux. Engine SHA-256, platform and per-check XDG_DATA_HOME/XDG_CONFIG_HOME/XDG_CACHE_HOME isolation are recorded in [results.json](results.json). All five checks exited 0 with PASS markers and no script/parse/FAIL diagnostics:

- `player_setup`: ownership, both synthetic combinations, equality, crossing, lifecycle/focus, remapping, ladder, campaign isolation and menu transitions.
- `jump_assists`: existing solo coyote/buffer/corner behavior.
- `contextual_interaction`: portal proximity, remapping and input lock.
- `front_end_navigation`: competing/duplicate actions, failed destinations/retries and detached menus.
- `two_levels`: existing solo portal, level transition/carry-over, ladder and final-key route.

Base-to-candidate `git diff --check` passed. All stdout/stderr logs are retained beside the JSON report. GameMode bus/socket errors, ObjectDB shutdown warnings and resource-in-use shutdown messages remain visible in stderr; these are not represented as warning-free execution. The test processes exited successfully and emitted no runtime script or parse failure. No claim of leak remediation is made.

## Independent regression and edge checks

Commands, isolated XDG directories, exits and log hashes are retained in [independent-probes.json](independent-probes.json).

- Retained `../independent/focus-ladder-repro.gd`: exit 0; before focus contact count was 1, the player climbed, contact remained 1 after focus loss, and fresh up resumed climbing (`RETRY_CLIMB climbing=true`). This independently reproduces the former defect's scenario against this candidate. The main integration check also asserts this behavior.
- [Adapter edge probe](adapter-edges.gd): exit 0 with PASS. Multiple equivalent keyboard sources retain movement until the last release; key echo and a second held jump source do not retrigger; a fresh press after full release does jump. A pad owner ignores a different pad and keyboard; digital input takes precedence over an opposing stick and releasing it restores the held stick; clearing input removes axes and jump edges.

## Pending and unverified

- **Two physical controllers remain pending and non-blocking for issue #21**, per the explicit user decision. No real enumeration, device mapping, simultaneous physical input, unplug/reconnect or OS focus test was run here. The deferred checklist remains unchecked in E04-01 and the acceptance decision.
- The user's keyboard/controller report lacks controller model, OS, engine/export version, exact scene and build. Join/leave, jump/crouch/ladder, crossing, hotplug/focus, audio and save preservation were not reported as human observations.
- Human UI/readability, audio, accessibility, instruction clarity, target window/device results and child playtesting remain unverified. Existing asset-rights/release work remains open.
- Windows, macOS, browser/export behavior and target-device compatibility were not tested. These are Linux source/headless checks, not an exported release build or hardware playtest.
- Godot MCP server reported the editor bridge disconnected; no editor live inspection or visual/audio/controller evidence is claimed.
- Campaign camera/recovery/shared exits, cooperative health/assists and full campaign routes remain later E04 work. The playable-slice evaluation gate remains in force.

No blocker remains for this exact candidate under the revised prototype acceptance. Source, acceptance or base changes require renewed verification; evidence-only additions in this excluded directory do not change the verified source manifest.
