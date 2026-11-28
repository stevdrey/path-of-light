# E04-01 player input and character assignment evidence

Initial implementation evidence: 2026-11-15. Human-report update: 2026-11-27. Scope: [issue #21](https://github.com/stevdrey/path-of-light/issues/21), with the setup/practice-room boundary explicitly approved by the user. This is the input foundation for E04, not complete campaign co-op.

## Issue closure and deferred validation

On 2026-11-27, the user explicitly authorized creating the PR with the available evidence and leaving the unavailable **two-physical-controller test pending as a non-blocking follow-up for closing issue #21**. See the [acceptance decision and follow-up checklist](verification/issue-21/hardware/2026-11-27-acceptance-decision.md) and [backlog tracking](backlog/issues/E04-01.md#closure-decision-and-deferred-hardware-follow-up).

Available evidence consists of synthetic engine checks for both device combinations and the user's limited keyboard + controller observation. Two-controller hardware, missing human-test metadata and unreported physical interactions remain unverified; accepting this evidence for prototype issue closure does not certify them or waive release/device validation. Historical blocked verdicts below predate this explicit acceptance decision.

## Implemented behavior

The main menu opens **PRÁCTICA · DOS JUGADORES**. Devices explicitly join a free slot with Enter / Start and leave with Backspace / Back. A keyboard can own one slot and a controller the other; two separate controllers can own both. Duplicate claims, a third owner and disconnected device claims are rejected. Slot identities are Lila/triangle and Sol/square, using provisional existing character visuals and the same movement/animation scene. Joining does not execute the scripted intro. Players can cross without pushing or standing on each other; world collisions and ladder movement remain active.

Input tracks each owned device independently. Keyboard controls honor Options remapping; controller controls are fixed as documented in the README. Held jump does not repeat after landing. Disconnect clears and removes only that owner; reconnect requires an explicit join. Focus loss neutralizes held controls and movement transients. Each room entry starts without owners; device IDs and input state are never saved. The room has no hazards, health, collectibles or campaign progress writes. The existing solo campaign retains its global keyboard strategy and scripted intro.

## Reproducible checks and candidate

Base commit: `0e7e6dbbf78df8bea4f24bf95c0c5c6f0be535a9`. The November 15 automated candidate is identified by the complete source file hashes and aggregate source manifest in [results.json](verification/issue-21/results.json). Generated evidence under `docs/verification/` is excluded from that manifest to prevent recursive hashes. Engine identity and SHA-256, platform, commands, isolated XDG paths and log hashes are retained there. Later documentation updates are not part of that historical manifest. No release build/export is asserted.

PR preparation checks are recorded separately in [pr-preparation/results.json](verification/issue-21/pr-preparation/results.json); the original evidence remains preserved. The PR candidate's independent verification is recorded in [pr-candidate/final-integration-report.md](verification/issue-21/pr-candidate/final-integration-report.md).

```bash
python3 src/tests/run_player_setup_checks.py \
  --godot /opt/Godot/Godot_v4.8-beta3_linux.x86_64 \
  --output docs/verification/issue-21
git diff --check
```

Five focused checks pass on Linux with Godot `4.8.beta3.official.c51ff06e8`:

| Check | Evidence covered |
| --- | --- |
| `player_setup_integration.gd` | Raw-event keyboard + controller and two-controller input; connection inventory fixture; duplicate/full/disconnected claims; equal physics parameters and jumps; independent motion/crouch/climb; deadzone; held jump; remapped keys; physical player pass-through; safe leave/disconnect/rejoin/focus; campaign state isolation; menu entry/return and fresh production room. |
| `jump_assists_integration.gd` | Existing solo coyote time, jump buffer and corner correction. |
| `contextual_interaction_integration.gd` | Existing portal proximity, remapped interaction and lock behavior. |
| `front_end_navigation_integration.gd` | Competing/duplicate solo menu actions, failed scene requests and retries. |
| `two_levels_integration.gd` | Existing two-level solo route and collectible/door progression. |

These are synthetic engine checks, **not hardware/controller or human playtest observations**. The fixture overrides only the connection inventory; events use `Input.parse_input_event`, and disconnect/reconnect uses the engine signal. The production connection check still reads `Input.get_connected_joypads()`.

The initial test attempt exposed an invalid test-only assumption that the connection signal could register synthetic devices; it failed parsing and was replaced by the explicit connection-inventory fixture. Another initial test sampled a deferred leave before it ran; checks now wait for idle frames. Neither failed attempt is counted as passing evidence. Final retained logs are from the documented candidate.

The sandbox reports unavailable desktop GameMode/DBus and ObjectDB shutdown warnings in some checks. These are retained in stderr logs; passing means exit 0, a PASS marker and no script/parse/FAIL diagnostic, not warning-free output. The MCP editor bridge was offline; headless editor import reported socket restrictions, so local engine parse/runtime checks were used. No MCP live inspection is claimed.

## Independent verification

The initial independent review found that focus loss cleared ladder overlaps, preventing a stationary player from climbing again. The correction separates transient input clearing from relocation reset and adds a focus/resume ladder regression. The [independent revalidation report](verification/issue-21/independent/revalidation/final-integration-report.md) records a functional PASS for corrected manifest `198c3bd18dc7b28853fb93608d432f6ee0bedcae1d7ee50804d106a6084773f4`, with overall acceptance blocked on hardware evidence at the time of review. That verdict applies to its recorded candidate, not later documentation updates or the unspecified build in the human report below. A passing automation result cannot clear physical-device criteria.

## Human-reported observation

On 2026-11-27, the user reported testing with a keyboard and a controller: both players were identifiable and moved correctly and independently. This provides a limited human observation for that combination; the agent did not directly witness the test. See the [user report](verification/issue-21/hardware/2026-11-27-user-report.md).

The controller model, OS, exact scene, engine/export version and tested build were not specified. The report does not establish joins/leaves, reconnects, focus changes, collisions or other actions. It cannot be assigned to an exact candidate or used as evidence for two physical controllers. No runtime behavior was changed to record this report.

## Pending observations and boundaries

- Physical keyboard + controller: player identification and independent movement were reported by the user on November 27; device/build details and remaining interaction/hotplug checks are still missing. Two physical controllers: no observation supplied; hardware remains unavailable. Record controller models, mappings, OS/build, hot-unplug/reconnect, simultaneous actions and any failures before checking off the full hardware criterion.
- Human evaluation: the user reports player identification and movement as above. Audio, accessibility, join/leave instruction clarity, UI at target window sizes, jump sounds and ladder controls were not reported. Final Lila/Sol artwork and a character selector are not supplied by this issue.
- Windows, macOS, browser exports, real-device focus transitions and exported joypad mapping/hotplug behavior: not run.
- Campaign camera separation/relocation, cooperative health/revival/assists, shared pickups/exits, and completing campaign routes with two players remain #22/#23. Practice uses a fixed bounded camera and no health. No campaign scope expansion or playable-slice gate approval is implied.
- Existing asset provenance and release-clearance work remains open; this change adds code-authored shapes, not externally sourced character art or new audio.

For the hardware follow-up: open Practice, join keyboard + pad, try simultaneous opposing motion/jumps/crouch/ladder use and crossing, leave/rejoin each slot, unplug/reconnect the pad while holding controls, and alt-tab while moving. Repeat with two controllers, including a third unowned device, then return to JUGAR and confirm the solo route and saved campaign facts. Attach observations to this evidence for the exact tested build; do not infer them from synthetic results.
