# PR #51 independent revalidation

**Verdict: PASS for the accepted practice-room scope.** The independent verifier reviewed source commit [`a3d0d4e`](https://github.com/stevdrey/path-of-light/commit/a3d0d4efbca2fe78bec276d0f7f3bb388bfa2203) against prior PR head `8e35fde6fca4c5c3d088d070796a06fd57ff58b4`. The SHA-256 source manifest is `63e7c7ac5322b7014ac6547a8d7e75f2f53e83f2cca7b16198744232dcdab031` for 442 files. The later evidence-only commit adds this report under `docs/verification/`, which the runner excludes from the source manifest.

The regression failed with the previous adapter when Space was pressed with Up held. On the corrected source, it passes for both Up and W. The keyboard player jumps after landing with either key still held, the controller player stays grounded, and Space repeat events leave the keyboard player grounded after landing. A separate probe also verified Space with both shared keys held, a release-and-repress jump, and keyboard movement on the ladder.

Both implementation and independent runs passed all five focused checks with exit code 0 and no script, parse, or assertion failure diagnostics.

| Check | Coverage |
| --- | --- |
| `player_setup` | Keyboard jump regression, owned keyboard and controller input, ladder-to-platform traversal, controller menu entry and return, and campaign state isolation |
| `jump_assists` | Solo jump timing and assists |
| `contextual_interaction` | Solo interaction and remapping |
| `front_end_navigation` | Solo menu transitions and retry behavior |
| `two_levels` | Two-level solo progression |

The verifier also confirmed `git diff --check` and that the tracked source matched the tested commit. Runs used Godot `4.8.beta3.official.c51ff06e8` on Linux x86-64 with isolated XDG data, config, and cache directories. The engine SHA-256 was `746a2bc89508d07801fe9ba9bbeaad5be0c74e05f13867977b314f2457f42701`.

```bash
python3 src/tests/run_player_setup_checks.py \
  --godot /opt/Godot/Godot_v4.8-beta3_linux.x86_64 \
  --output "$(mktemp -d /tmp/path-of-light-21-review-fixes.XXXXXX)"
git diff --check 8e35fde6fca4c5c3d088d070796a06fd57ff58b4 a3d0d4efbca2fe78bec276d0f7f3bb388bfa2203
```

The checks exercised synthetic inputs with the headless engine. Physical two-controller validation remains a non-blocking follow-up under the [acceptance decision](../hardware/2026-11-27-acceptance-decision.md). Visual, audio, and exported-platform checks were not run for this revision.
