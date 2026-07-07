# Manual Test Checklist — LAND BERESHIT

Use Garmin simulator or a real Forerunner 165.

## Launch and controls

- [ ] App launches.
- [ ] Start screen appears.
- [ ] Title is readable: `LAND BERESHIT`.
- [ ] `START` begins game.
- [ ] `UP` rotates/steers left.
- [ ] `DOWN` rotates/steers right.
- [ ] Holding `UP/DOWN` rotates continuously if supported.
- [ ] Tapping `UP/DOWN` still gives useful rotation.
- [ ] `START` thrusts.
- [ ] Holding `START` thrusts continuously if supported.
- [ ] Tapping `START` gives useful thrust bursts.
- [ ] `BACK` pauses from gameplay.
- [ ] `START` resumes from pause.
- [ ] `BACK` from pause returns to title.

## Physics and game rules

- [ ] Fuel decreases during thrust.
- [ ] Gravity pulls lander down.
- [ ] Horizontal velocity works.
- [ ] Vertical speed works.
- [ ] Altitude updates.
- [ ] Lander collides with terrain.
- [ ] Safe landing succeeds on pad.
- [ ] Fast landing crashes.
- [ ] Tilted landing crashes.
- [ ] Landing off pad crashes.
- [ ] Side drift on pad can crash when above threshold.
- [ ] Low fuel warning appears.
- [ ] Too-fast warning appears near the surface.
- [ ] Score increases on successful landing.
- [ ] Fuel/clean landing bonuses appear on success.
- [ ] High score persists after app restart.

## Levels

- [ ] Level 1 loads with wide pad and forgiving thresholds.
- [ ] Level 2 loads after successful Level 1 landing.
- [ ] Level 3 loads after successful Level 2 landing.
- [ ] After Level 3, levels continue/repeat with harder tuning pattern.
- [ ] Game is hard but fair.

## Feedback and polish

- [ ] Thruster flame appears while thrusting.
- [ ] Crash explosion appears on impact.
- [ ] Success glow appears on touchdown.
- [ ] Success vibration works on real device.
- [ ] Crash vibration works on real device.
- [ ] Thrust vibration is not annoying; disable/reduce if too frequent.

## Forerunner 165 visual QA

- [ ] UI readable on 390×390 AMOLED.
- [ ] No important UI clipped on round screen.
- [ ] HUD values are readable while playing.
- [ ] Terrain and landing pad are visually distinct.
- [ ] Lander remains readable over terrain/background.
- [ ] App runs 5–10 minutes without crash.

## Store/IP safety

- [ ] No Atari Lunar Lander names/assets/branding/vector art/screenshots/logos are used.
- [ ] No official SpaceIL/IAI/NASA logos or real mission assets are used.
- [ ] App uses no network and no personal data collection.
