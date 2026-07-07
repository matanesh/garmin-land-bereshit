# LAND BERESHIT

A small, premium lunar landing game for Garmin Connect IQ watches.

**LAND BERESHIT** is a watch-native homage to the lunar-lander genre: descend toward a rugged moon surface, manage limited fuel, slow your vertical and horizontal velocity, and touch down gently on a glowing landing pad.

No Atari, SpaceIL, IAI, NASA, or real mission assets/logos are used.

## Target

- Platform: Garmin Connect IQ
- App type: Device App / Watch App (`watch-app`)
- Language: Monkey C
- Primary device: Garmin Forerunner 165
- Screen: 390×390 round AMOLED
- Products: `fr165`, `fr165m`

## Controls

Implemented control mode: **rotation lunar lander**.

| Button | Action |
|---|---|
| `UP` | Rotate lander left |
| `DOWN` | Rotate lander right |
| `START` / `ENTER` | Thrust / play / retry / next level |
| `BACK` / `ESC` | Pause / back to title |

The delegate supports both hold input and tap fallback. If physical-device testing shows that multi-button rotation/thrust is too awkward, the recommended future simplification is arcade mode: `UP/DOWN` horizontal impulses and `START` vertical thrust, with the lander visually upright.

## Gameplay rules

- Land on the flat glowing pad.
- Keep vertical speed below the level threshold.
- Keep horizontal drift below the level threshold.
- Keep the lander nearly upright.
- Fuel is limited and burns while thrusting.
- Landing off-pad or too fast/tilted causes an impact.

## Physics model

The game uses a stable tick-based 2D physics model:

- 50 ms repeating timer.
- Integer fixed-ish scale (`LB_SCALE = 10`) for positions.
- Gravity adds downward velocity each tick.
- Thrust reduces vertical velocity and adds horizontal acceleration based on current angle.
- `UP/DOWN` adjust angle with a per-level rotation speed.
- Collision checks lander foot position against interpolated moon terrain.

This is tuned for a watch game rather than physical realism.

## Levels

At least three terrain/tuning tiers are implemented:

1. **Level 1** — wide pad, forgiving speeds, more fuel.
2. **Level 2** — smaller pad, stronger challenge.
3. **Level 3** — rugged terrain, small pad, less fuel, tighter thresholds.

After Level 3, the terrain/tuning pattern repeats through levels.

## Scoring

Successful touchdown awards:

- base landing points,
- harder/smaller pad bonus,
- remaining fuel bonus,
- clean landing bonus based on low speed and low angle.

The high score is stored locally with `Toybox.Application.Storage`.

## Visual direction

Modern Israeli moon mission / neon vector hybrid:

- deep AMOLED black/blue space,
- subtle star field,
- blue Earth glow in the background,
- soft gray/blue moon terrain,
- cyan/green landing pad,
- white/gold/cyan lander,
- orange/gold thruster flame,
- red/orange crash feedback,
- green touchdown success glow,
- compact telemetry HUD.

## Build instructions

Hebrew quick instructions for compiling, simulator usage, and copying the ready `.prg` to a real watch are in [`docs/compile-instructions.md`](docs/compile-instructions.md).

```bash
cd /root/garmin-land-bereshit
source tools/env.sh
monkeyc -o bin/LandBereshit.prg -f monkey.jungle -d fr165 -y "$CIQ_KEY" -w
```

Release package:

```bash
monkeyc -e -r -o bin/LandBereshit.iq -f monkey.jungle -y "$CIQ_KEY" -w
```

Current local build status: **successful**.

## Simulator instructions

Start the CIQ simulator, then run:

```bash
cd /root/garmin-land-bereshit
source tools/env.sh
monkeydo bin/LandBereshit.prg fr165
```

On this Linux host, `connectiq` currently fails because `libsecret-1.so.0` is missing, so GUI simulator testing must be done after installing that dependency or on a Windows/macOS CIQ simulator.

## Manual testing

See [`docs/manual-test-checklist.md`](docs/manual-test-checklist.md).

Minimum manual pass:

- launch app,
- start game,
- verify rotation/thrust/fuel/gravity,
- land safely on pad,
- crash when landing too fast/off-pad/tilted,
- verify Level 2 and Level 3,
- check haptics on real device,
- run for 5–10 minutes.

## Known limitations

- Physical-device control comfort still needs validation.
- Simulator could not be launched on this host due missing Linux library.
- Vibration behavior is guarded and compiled, but requires real device validation.
- Terrain is predefined rather than procedurally generated.
- No screenshots/store assets yet.

## Future improvements

- More terrain levels.
- Procedural moon terrain.
- Multiple landing pads.
- Difficulty selection.
- Better telemetry HUD.
- Cinematic intro.
- Replay/ghost path.
- Store icon/screenshots.
- Support more Garmin devices.
