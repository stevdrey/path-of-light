# Path of Light

A 2D platformer in development with Godot. Explore two levels, collect diamonds and keys, avoid hazards, and find a secret chamber. The game design document is in [GDD.md](GDD.md), and more project details are available in [src/README.md](src/README.md).

## Documentation

See the [documentation index](docs/README.md), [roadmap](docs/ROADMAP.md), [backlog](docs/backlog/README.md), and [wiki source](docs/wiki/Home.md).

## Requirements

- Godot **4.8 beta 2**: the version used to test importing the project. The `project.godot` file specifies Godot 4.8 and the Compatibility renderer; other versions have not been verified for this configuration.
- Git, to clone the repository.

## Open and run

1. Clone the repository:

   ```bash
   git clone git@github.com:stevdrey/path-of-light.git
   ```

2. Open Godot and select **Import** in the Project Manager. Select the `project.godot` file in the cloned folder and open the project.
3. Wait for the editor to finish importing the assets.
4. Press **F5** or click **Run Project**. The main menu will open.

During the first import, music loading errors may appear before the files are ready. If they persist after importing, close and reopen the project.

The repository includes the `godot_mcp` plugin, which is enabled in the project settings. The `.godot/` cache folder is generated locally.

## Default controls

- **A/D or left/right arrows:** move.
- **Space, W, or up arrow:** jump.
- **W or up arrow:** interact and climb ladders.
- **S or down arrow:** climb down ladders.
- **Esc:** pause; **R:** restart.

Controls and volume can be adjusted from the game menu. **OPCIONES → AYUDAS** and **Esc → AYUDAS** offer three independent assists: five hearts instead of three, more frequent safe points, and falls without heart loss. All start off, apply immediately and are saved on this device. Assists keep the same content and rewards; contact damage can still deplete hearts and restart the level.

**PRÁCTICA · DOS JUGADORES** opens the input setup/practice room. With a controller, highlight that option with the D-pad and press **A**. In the room, press **Enter** on the keyboard or **Start** on each controller to claim a free character slot. The keyboard is one device; two controllers can also join without a keyboard player. Use the configured keyboard controls, or a controller's **left stick/D-pad**, **A** to jump, **up** to climb and **down** to crouch/descend. **Backspace** or controller **Back** releases that device's slot. If Backspace is mapped to a practice action, use **Shift + Backspace** to release the keyboard slot. Enter can serve its configured practice action after the keyboard joins. A disconnected controller must explicitly join again. To return to the main menu, press **Esc** or click **VOLVER AL MENÚ**. Controller **B** (the right face button) also returns to the menu from a controller that owns a slot, or from any connected controller when the room is empty. Lila (triangle) and Sol (square) use temporary figures with equal movement and no player collision. Practice does not save campaign progress. Campaign co-op awaits #22/#23. The user reported identifiable players and independent movement with keyboard + controller; physical two-controller validation remains pending as a user-approved, non-blocking follow-up for #21. Broader hardware/human evaluation remains unverified. See [input evidence](docs/player-input-evidence.md).

## Recovery in the solo prototype

With assists off, a hit or fall costs one heart. Falls return to the last visited safe point while keeping the current attempt's items. Losing all hearts or pressing **R** restarts the current level from its beginning with full health (three hearts, or five with extra hearts enabled), restores its pickups and crates, and discards the attempt's inventory changes. Totals carried into level two are retained. On the final completion screen, **R** starts again from level one. Recorded secret visits and completed levels survive retries and are saved locally between application launches; hearts, inventory and safe points remain attempt state. See the [save contract and evidence](docs/campaign-save-evidence.md) for backup recovery, migration and unverified platform boundaries.

Returning to the menu and selecting **JUGAR** starts another attempt from level one and keeps those campaign records. There is currently no destructive new-campaign menu action. If a restart cannot load its scene, the game reports the error and leaves retry and pause available.

**MAPA DE NIVELES** in the main menu, pause and final completion screen shows the two existing routes. Completing level one opens level two; completed levels remain replayable. Map selection starts the chosen level with full configured hearts and empty inventory, retaining campaign records and assists. The ordinary exit between levels still carries health and totals forward. Returning to the map from pause leaves that attempt. See the [map contract and evidence](docs/campaign-map-evidence.md) for validation and remaining usability/platform limits.

See the [attempt recovery evidence](docs/attempt-recovery-evidence.md) for checks and remaining playtest limitations.

Changing the heart cap preserves missing hearts, with at least one remaining heart when disabling; it cannot revive a defeated character. Changing checkpoint frequency retains the last visited safe point for the current attempt. See the [assist evidence](docs/accessibility-assists-evidence.md) and [ADR 0005](docs/adr/0005-configurable-assists.md) for the prototype rules and validation limits.

## Import files

By project choice, Git ignores `*.import` files. Godot regenerates them when importing assets, but they also store identifiers and import settings: a fresh copy may use default values and differ from the original configuration. The [Godot documentation recommends versioning these files](https://docs.godotengine.org/en/4.7/tutorials/assets_pipeline/import_process.html#files-generated). Check the results when changing import settings or working from another copy.

See the [import and integration-test baseline](docs/import-test-baseline.md) for repeatable commands, observed import errors, metadata comparison and limitations.

## Licenses and assets

The original game code in `src/**/*.gd` is distributed under the [MIT License](LICENSE). This license does not change the terms for third-party assets or automatically cover images, fonts, or sounds.

- The `addons/godot_mcp` plugin has its own [MIT License](addons/godot_mcp/LICENSE).
- The Fredoka font is distributed under the [SIL Open Font License 1.1](assets/fonts/fredoka/OFL.txt).
- Sound credits and documented licenses are in [assets/sounds/CREDITS.md](assets/sounds/CREDITS.md).
- The [asset provenance audit](docs/asset-provenance-audit.md) records the reviewed baseline, file-level evidence, and outstanding clearance or replacement actions.
- The provenance and redistribution permissions for some visual assets and generated audio still need to be verified. In particular, the [SFX Engine terms](https://sfxengine.com/terms-of-service) restrict the redistribution of sound effects as standalone files. Their presence in this repository does not imply an open license to reuse them; the applicable terms must be reviewed or the files replaced before distributing them in that form.

Therefore, it has not yet been verified that **all game assets** can be redistributed and modified as open content. The code and assets have different license scopes.

**MAPA DE NIVELES → DESCUBRIMIENTOS Y RECOMPENSAS** shows the saved secret-chamber discovery. Schema-2 saves retain separate discovery, world-reward and character-unlock records and migrate earlier saves with byte-preserved archives. World rewards and the prototype unlock remain locked until explicitly authored finales exist; the two experimental levels do not count as a completed campaign. See [reward persistence evidence](docs/campaign-rewards-evidence.md).
