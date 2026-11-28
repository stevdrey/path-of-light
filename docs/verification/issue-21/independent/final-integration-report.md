# Independent verification: issue #21 / E04-01

Date: 2026-11-15. Verdict: **FAIL** for this exact candidate; physical-device acceptance is additionally **BLOCKED**. This review was performed by a separate fresh verifier against the acceptance criteria and the user-approved setup/practice-room boundary. Candidate source was not edited. Nothing was published, merged or sent externally.

## Exact candidate and environment

- Base/HEAD: `0e7e6dbbf78df8bea4f24bf95c0c5c6f0be535a9`.
- Working-tree source manifest: `d587a5ae37779efc0b5c55ccb30d430e690a163e0c8b3579ad38a9aecb743c35`.
- Independently recomputed all 440 tracked and nonignored untracked source hashes before review; every hash and the aggregate matched the supplied `../results.json`. Recomputed after source inspection and runtime checks: no source changes. Files under `docs/verification/` are excluded consistently with the candidate manifest.
- Godot `4.8.beta3.official.c51ff06e8`; executable SHA-256 `746a2bc89508d07801fe9ba9bbeaad5be0c74e05f13867977b314f2457f42701`.
- Linux `7.3.3-300.fc45.x86_64`, glibc 2.44. Test processes used separate temporary XDG data/config/cache roots. See this directory's `results.json` for individual commands, environments and log hashes.
- Godot MCP server `2026.11.04` reported the editor bridge disconnected and port 9080 already bound; live editor inspection was unavailable. Headless engine checks were used. No physical controller or human playtest occurred.

## Finding

### P2: Focus loss discards a ladder contact that cannot be restored while overlapping

Location: `src/ui/scripts/player_setup.gd:181`, reached by the focus-out handler at lines 203–208.

`_neutralize()` invokes `MovementComponent.reset_after_relocation()`, which clears `nearby_ladders` and `ladder_contacts`. Focus loss does not relocate the player or end their Area2D overlap. Consequently, the ladder never emits another `body_entered` event while that character remains inside it. Releasing and pressing Up again cannot climb; the player must leave the ladder horizontally and return to recover. This affects either device owner and contradicts the stated safe focus recovery/continued shared-ladder behavior.

Independent engine reproduction: join controller 0 through the connection-inventory fixture, place it at the ladder base, start climbing, release Up, emit the room's focus-out notification, wait for it to settle, then press Up again. Initial ladder contacts were 1 and climbing was true; after focus loss contacts were 0 and the retry remained `climbing=false` at `(480, 479.9253)`. The expected recovery assertion exits 1. The physical focus transition itself was simulated, not observed through the OS.

Retained reproducer: `focus-ladder-repro.gd`; output: `focus-ladder.stdout.log` and `focus-ladder.stderr.log`. Original check used `/tmp/issue21-focus-ladder.gd` with isolated XDG root `/tmp/issue21-verifier-focus-y_l4xf1_`. To repeat, set separate temporary XDG roots and run the retained script using Godot `--headless --path <project> --script <absolute-path-to-focus-ladder-repro.gd>`.

The correction should clear input, velocity and jump/climb intent without losing still-valid overlap registrations, or explicitly rebuild those registrations. Reverify climbing after focus recovery at both the base and mid-ladder; rerun the exact-candidate checks after any change.

## Acceptance mapping

| Criterion | Result | Evidence and limits |
| --- | --- | --- |
| Distinct device ownership | PASS (synthetic) | Source filters keyboard and joypad IDs; joins reject duplicate, full and disconnected owners. Independent run covers keyboard + pad and two pads without cross-control. Production inventory uses `Input.get_connected_joypads()`; tests override inventory only. |
| Safe join and leave | PASS (synthetic join/leave); FAIL for documented focus recovery | Deferred join/leave, fixed safe spawn positions, independent removal, disconnect/reconnect and fresh-room behavior pass. Focus reset invalidates an active ladder overlap as described above. |
| Equal abilities | PASS (review and synthetic physics) | Both slots reuse the same scene and movement code; parameters/jumps match; each device independently moves, crouches and climbs before focus loss. No final protagonist artwork or selector is asserted. |
| No player collision | PASS (synthetic physics) | Mutual body collision exceptions and actual opposing traversal allow pass-through; world floor remains solid. |
| Exercise keyboard + controller and two controllers | PASS for synthetic dispatch; BLOCKED for physical devices | Independent supplied suite passes both combinations through raw engine events and explicit connection inventory. No physical-device observations, controller model/mapping evidence, OS focus recovery or physical hotplug observations are available. The unchecked hardware criterion must remain open. |
| Exact-build evidence and relevant documentation | PASS with this failure recorded | Full manifest verified twice; independent runner logs and this report retained. ADR, backlog, README/GDD and evidence disclose practice-only scope, hardware gaps and pending campaign issues. Passing supplied tests alone do not establish safe focus recovery. |
| Preserve solo route and scope gate | PASS for focused regression/review | Solo jump assists, contextual interaction, menu navigation and two-level progression independently pass. Practice has no campaign progress writes and menu entry/return state isolation passes. Campaign two-player camera/health/revival/exits remain #22/#23; broader campaign and playable-slice approval remain open. |

## Commands and outcomes

```bash
python3 src/tests/run_player_setup_checks.py \
  --godot /opt/Godot/Godot_v4.8-beta3_linux.x86_64 \
  --output docs/verification/issue-21/independent
git diff --check
```

All five supplied checks passed independently: `player_setup`, `jump_assists`, `contextual_interaction`, `front_end_navigation`, `two_levels`. Whitespace validation passed. Additional focus/ladder check failed as described. The retained logs include unavailable GameMode/DBus and ObjectDB shutdown warnings; no clean-warning or leak-free claim is made.

Source review included the owned input adapter, practice room, menu call site, movement/control strategies, ladder registration, shared character scene, keyboard settings/remapping, candidate tests and evidence, GDD co-op/scope requirements, roadmap, backlog and ADR.

## Remaining limitations

No physical keyboard/controller or two-controller session, human visual/audio/controller/accessibility evaluation, export, Windows, macOS or browser check occurred. The MCP bridge was offline. Campaign co-op and asset/release clearance are outside this approved foundation and remain unverified. This verdict applies only to the manifest above; source changes invalidate it and require fresh independent verification.
