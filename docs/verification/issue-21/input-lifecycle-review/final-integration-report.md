# PR #51 independent revalidation of input lifecycle and test diagnostics

**Verdict: PASS for the reviewed practice-room scope.** The independent verifier checked [source commit `8996516`](https://github.com/stevdrey/path-of-light/commit/8996516999a00d9a81c23e5a1db134320a3a0b5b) against prior PR head `16173928ac8f107581f7e64f5236d6b364016f26`. The PR base was `0e7e6dbbf78df8bea4f24bf95c0c5c6f0be535a9`. The verifier matched 443 source file hashes to the tested commit and verified the raw output hashes for the five focused checks. The source manifest SHA-256 was `a56e2eea08d0bd1c6da8fa1bbcf8a78079086374a5f9a87128f535a59095a0de`. The final evidence commit adds this report under `docs/verification/`, which the runner excludes from that manifest.

| Finding | Revalidation |
| --- | --- |
| F01 · Keyboard slot leave | Backspace mapped to movement moves only the keyboard player. Shift + Backspace releases that slot with the mapping active. The controller keeps its character and can move, and the keyboard can rejoin. A campaign-only Restart mapping leaves plain Backspace available. An independent probe also exercised mapped Enter and ignored modifier-chord repeats. |
| F02 · Controller cancellation | Connected B returns from a fresh empty room and after the last player leaves. In an occupied room, B works for a connected owner. The check rejects connected controllers without slots and disconnected events with or without stale ownership. The independent probe also covered a keyboard-only occupied room. |
| F03 · Documentation and evidence | README, ADR 0002, the room instructions, and the evidence page describe the tested controls. The current link identifies this report. Earlier reports remain available for their respective commits. |
| F04 · Diagnostic scope | The exact Godot resource-at-exit line is allowed only on `two_levels` stderr. Classification tests reject the same line in other checks or on stdout, unrelated engine errors, and any script, parse or assertion failures. An independent runner probe verified that a permitted line still requires exit 0 and a PASS marker. |

The five focused Godot checks (`player_setup`, `jump_assists`, `contextual_interaction`, `front_end_navigation`, `two_levels`) passed in both runs. Three Python diagnostic tests and `git diff --check` also passed. The two standalone recovery scripts exited 0 in both runs. `attempt_recovery` reported PASS on both levels, and `assist_recovery` reported PASS for all eight assist combinations on both levels.

The environment was Linux x86-64 with Godot `4.8.beta3.official.c51ff06e8` and isolated XDG state for each run. The engine SHA-256 was `746a2bc89508d07801fe9ba9bbeaad5be0c74e05f13867977b314f2457f42701`. Reproduce the checks from the repository root:

```bash
godot=/opt/Godot/Godot_v4.8-beta3_linux.x86_64
PYTHONDONTWRITEBYTECODE=1 python3 -m unittest src.tests.test_player_setup_runner
python3 src/tests/run_player_setup_checks.py --godot "$godot" \
  --output "$(mktemp -d /tmp/path-of-light-21-input-review.XXXXXX)"

for check in attempt_recovery assist_recovery; do
  storage=$(mktemp -d /tmp/path-of-light-21-recovery.XXXXXX)
  XDG_DATA_HOME="$storage/data" XDG_CONFIG_HOME="$storage/config" XDG_CACHE_HOME="$storage/cache" \
    "$godot" --headless --path . --script "res://src/tests/scripts/${check}_integration.gd"
done

git diff --check 16173928ac8f107581f7e64f5236d6b364016f26 8996516999a00d9a81c23e5a1db134320a3a0b5b
```

Raw outputs are local. The runs emitted GameMode/DBus messages and ObjectDB shutdown warnings. The focused runner permitted the exact `two_levels` teardown diagnostic. The implementation run of standalone `attempt_recovery` also emitted a resource-at-exit error after both PASS markers. The independent recovery run did not emit that error. The focused runner exception still applies only to `two_levels`.

This revalidation used synthetic input. Physical two-controller validation remains a pending, non-blocking follow-up. No new visual, audio, or export observations were collected. [Acceptance decision](../hardware/2026-11-27-acceptance-decision.md)
