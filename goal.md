# /goal — Continue LAND BERESHIT Garmin CIQ Game

You are a senior Garmin Connect IQ engineer, embedded game developer, and physics-game designer.

Continue the Garmin Forerunner 165 lunar landing game in:

```bash
/root/garmin-land-bereshit
```

Working title: **LAND BERESHIT**  
Fallback store-safe name: **Tiny Moon Lander**

## Current status

- Separate project created to preserve the existing `/root/garmin-sky-river-patrol` repo.
- Target: Garmin Forerunner 165 / 165 Music (`fr165`, `fr165m`), 390×390 round AMOLED.
- App type: Connect IQ `watch-app`.
- Language: Monkey C.
- Build artifacts already produced:
  - `bin/LandBereshit.prg`
  - `bin/LandBereshit.iq`
- Debug and release builds succeeded with SDK 8.4.1.
- Simulator could not be launched on this Linux host because `libsecret-1.so.0` is missing.

## Implemented

- Start, playing, pause, success, crash screens.
- Rotation/thrust control scheme:
  - `UP`: rotate left
  - `DOWN`: rotate right
  - `START/ENTER`: thrust / play / retry / next
  - `BACK/ESC`: pause/back
- Hold input plus tap fallback.
- Gravity, thrust, angle, velocity, fuel.
- Terrain interpolation and flat landing pad collision.
- Safe landing checks: pad, vertical speed, horizontal speed, angle.
- Crash reasons: missed pad, too fast, side drift, bad angle, off course.
- Three terrain/difficulty tiers; levels continue after tier 3.
- Score, fuel bonus, clean landing bonus, local high score.
- Premium AMOLED visual style: deep space, stars, Earth glow, neon pad, moon terrain, thruster flame, crash/success feedback.
- Vibration profiles for thrust, success, crash, guarded by API availability.
- Docs:
  - `README.md`
  - `docs/dev-status.md`
  - `docs/research-notes.md`
  - `docs/manual-test-checklist.md`
  - `docs/store-safety-notes.md`

## First commands to run

```bash
cd /root/garmin-land-bereshit
source tools/env.sh
monkeyc -o bin/LandBereshit.prg -f monkey.jungle -d fr165 -y "$CIQ_KEY" -w
```

Try simulator if available:

```bash
connectiq
monkeydo bin/LandBereshit.prg fr165
```

If Linux simulator fails with `libsecret-1.so.0`, install the missing package or test with Windows/macOS simulator or a real device.

## Next best milestone

Manual simulator/device tuning:

1. Verify button hold behavior.
2. Verify lander remains controllable with rotation scheme.
3. If rotation+thrust feels awkward, switch to arcade mode:
   - `UP`: horizontal impulse left
   - `DOWN`: horizontal impulse right
   - `START`: vertical thrust
   - lander remains visually upright
4. Tune gravity/thrust/fuel/safe speed thresholds until Level 1 is easy, Level 2 moderate, Level 3 tense but fair.
5. Validate UI on the round 390×390 screen.
6. Validate haptics on real device.
7. Capture screenshots for store readiness.

## Quality constraints

- Do not copy Atari Lunar Lander names, assets, vector graphics, screenshots, logos, or branding.
- Do not use official SpaceIL/IAI/NASA logos or mission assets.
- Keep permissions minimal; currently no permissions are needed.
- No network and no personal data collection.
- Preserve separate Garmin game projects; do not overwrite `/root/garmin-sky-river-patrol`.
