# ADR 0002: Local co-op ownership

Status: Accepted for the E04-01 practice-room boundary · 2026-11-15. Campaign integration remains proposed.

## Context

Current level scripts reference one character. The GDD proposes independent health and input with shared progress.

## Decision for E04-01

Implement device ownership and character assignment in a menu-accessible setup/practice room. The user explicitly approved this boundary on 2026-11-15; the campaign remains solo until E04-02/E04-03 provide camera, recovery and shared exits.

- One keyboard or one connected joypad owns each of two slots. A device cannot occupy both. Enter or controller Start claims the first free slot. Enter can serve a mapped practice action once the keyboard owns a slot. Controller Back releases its slot. Backspace releases the keyboard slot when it is free of practice bindings, and Shift + Backspace provides a reserved leave shortcut when Backspace is mapped. Campaign-only bindings such as Restart do not conflict with practice shortcuts.
- Escape and the return button take players back to the main menu. Controller B does the same for a connected slot owner, or any connected controller when the room is empty. The menu restores focus to the practice option, and controller A confirms the focused main-menu button.
- Slot 1 represents Lila and slot 2 Sol with temporary triangle/square markers and a named roster. Both reuse the same existing character scene and movement/animation code. This is provisional identity assignment, not final art, a selector or the campaign prototype-character unlock.
- `device_control.gd` receives raw events routed by the room, filters by device ID and tracks independent held sources and jump edges. It does not poll global action state. Keyboard mappings follow existing Options settings; pad controls use left stick/D-pad, A for jump, up to climb and down to crouch/descend. A 0.25 deadzone is rescaled independently on each axis. Up on a controller does not also jump.
- Joins/leaves are deferred out of input callbacks. Every join starts neutral at one of two unobstructed floor positions in a bounded, hazard-free room. Joining at an occupied position is safe because player bodies have mutual collision exceptions; both still collide with the world and share ladder behavior.
- Leaving removes only that device's character. Disconnection removes its slot without transferring ownership; reconnecting requires Start again. Focus loss clears held input, velocity and transient movement state. No roster/device ID is persisted.
- The room has a fixed overview camera, no health/hazards, pickups, exits or campaign records. No production shared-camera or cooperative health contract is implied.

Per-player health with a shared session for keys, exit and camera coordination remains proposed for the campaign.

## Alternatives and tradeoffs

Spawning two players in the existing campaign would expose single-character doors, health, HUD and camera assumptions before their owning issues are implemented. The separate room exercises the input foundation without introducing those partial campaign behaviors. Reusing global action polling would allow controller cross-control; the owned adapter instead sits behind the existing movement strategy. Temporary markers avoid inventing completed protagonist artwork.

## Acceptance evidence

See [input and assignment evidence](../player-input-evidence.md) for exact-candidate checks and hardware gaps. Synthetic keyboard + controller and two-controller events cover ownership, equal movement, pass-through, joins/leaves, disconnect/rejoin and focus loss. On 2026-11-27, the user reported identifiable players moving correctly and independently with a keyboard and controller, without supplying device/build details. The user subsequently authorized issue #21 closure with the available evidence and a documented, non-blocking physical two-controller follow-up because that hardware is unavailable. This acceptance does not assert hardware tests were run or establish release compatibility. Simultaneous depletion, revival, campaign camera separation and shared exits belong to E04-02/E04-03 and are not verified here.
