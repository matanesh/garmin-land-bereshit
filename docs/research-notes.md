# Research Notes — Garmin CIQ Lunar Lander

## Connect IQ / Forerunner 165 checkpoint

| Topic | Verified direction |
|---|---|
| App type | `watch-app` / Device App in `manifest.xml`. |
| Target products | `fr165` and `fr165m`. |
| Project structure | `manifest.xml`, `monkey.jungle`, `resources/*`, `source/*` classes. |
| Entry point | `Application.AppBase` subclass with `getInitialView()` returning `[View, InputDelegate]`. |
| Lifecycle | `initialize()`, `getInitialView()`, `View.onShow()`, `View.onHide()`, `View.onUpdate(dc)`. |
| Drawing | Render only from `View.onUpdate(dc)` using `Toybox.Graphics.Dc`. Use `WatchUi.requestUpdate()` after state changes/timer ticks. |
| Input | `WatchUi.InputDelegate`; `onKey`, `onKeyPressed`, `onKeyReleased`, `onSelect`, `onBack`. Keys: `KEY_UP`, `KEY_DOWN`, `KEY_ENTER`, `KEY_START`, `KEY_ESC`. |
| Timer/game loop | `Toybox.Timer.Timer.start(method(:onTick), periodMs, true)` and `stop()` on hide/non-playing state. Current tick: 50 ms. |
| Vibration | `Toybox.Attention.vibrate([new Attention.VibeProfile(strength, durationMs)])`, guarded by `Attention has :vibrate` and `System.getDeviceSettings().vibrateOn`. |
| Persistence | `Toybox.Application.Storage.getValue()` / `Storage.setValue()` for high score. |
| Display constraints | Forerunner 165 is round, 390×390, 65,536 colors, touch true, buttons `enter, up, menu, down, esc`. Safe visual area avoids edges. |
| Manifest | Version 3 manifest, `type="watch-app"`, app id UUID, `entry="LandBereshitApp"`, `launcherIcon`, `minApiLevel="5.0.0"`, no permissions. |

## Lunar-lander gameplay principles

- Gravity constantly pulls the lander downward.
- Thrust counters gravity and changes velocity.
- Horizontal velocity matters; drifting sideways at touchdown can crash.
- Vertical velocity matters; a fast descent crashes.
- Fuel is limited and burned while thrusting.
- Landing must be soft and nearly upright.
- A landing pad must be flat and distinct from rugged terrain.
- Hitting non-flat terrain, landing too fast, drifting too much, or being too tilted causes impact.

## Control decision

Implemented the recommended rotation scheme first:

- `UP`: rotate lander left.
- `DOWN`: rotate lander right.
- `START/ENTER`: thrust.
- `BACK/ESC`: pause/back.

The delegate supports both hold-style input (`onKeyPressed`/`onKeyReleased`) and tap fallback (`onKey`) so the game remains playable if the simulator/device emits repeated key events differently.
