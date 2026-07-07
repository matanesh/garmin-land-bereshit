# Development Status — LAND BERESHIT

Generated: 2026-07-07

## Environment / repository inspection

| Item | Status |
|---|---|
| Operating system | Linux `srv1422997`, kernel `6.8.0-110-generic`, x86_64 |
| Initial working directory | `/root/garmin-sky-river-patrol` |
| Existing Garmin project found | Yes: Sky River Patrol (`SkyRiverApp`, `manifest.xml`, `monkey.jungle`, resources, docs, built `.prg`/`.iq`) |
| Preservation decision | A new separate project was created at `/root/garmin-land-bereshit`; the existing Sky River Patrol project was not rewritten. |
| Java before env setup | `java` not on default PATH |
| Java after `source tools/env.sh` | OpenJDK 17.0.19 from `/root/garmin/jre` |
| Garmin CIQ SDK | Available at `/root/garmin/connectiq-sdk` |
| Monkey C compiler | Available: `monkeyc`, Connect IQ Compiler 8.4.1 |
| Simulator tools | `connectiq` and `monkeydo` available in SDK bin |
| Simulator launch status | Linux simulator cannot launch here: missing `libsecret-1.so.0` |
| `monkeydo` status | Cannot connect because simulator is not running |
| Signing key | Available through `CIQ_KEY=/root/garmin/keys/developer_key.der` after sourcing `tools/env.sh` |

## Current project files

Created project: `/root/garmin-land-bereshit`

- `manifest.xml` — watch-app manifest targeting `fr165` and `fr165m`, no permissions.
- `monkey.jungle` — `project.manifest = manifest.xml`.
- `resources/strings/strings.xml` — app name `LAND BERESHIT`.
- `resources/drawables/drawables.xml` and `launcher_icon.svg` — original simple launcher art, no official logos/assets.
- `source/LandBereshitApp.mc`
- `source/LandBereshitGame.mc`
- `source/LandBereshitView.mc`
- `source/LandBereshitDelegate.mc`
- `tools/env.sh`
- `docs/*`
- `goal.md`

## Build status

Debug build command:

```bash
cd /root/garmin-land-bereshit
source tools/env.sh
monkeyc -o bin/LandBereshit.prg -f monkey.jungle -d fr165 -y "$CIQ_KEY" -w
```

Result: **BUILD SUCCESSFUL**

Release build command:

```bash
monkeyc -e -r -o bin/LandBereshit.iq -f monkey.jungle -y "$CIQ_KEY" -w
```

Result: **BUILD SUCCESSFUL** for both configured devices.

Artifacts:

- `bin/LandBereshit.prg` — debug/sideload build, ~124 KB.
- `bin/LandBereshit.iq` — release package, ~28 KB.

## What can be built now

The app compiles for Forerunner 165 and Forerunner 165 Music with the local CIQ SDK.

## What needs manual setup/testing

- Linux simulator dependency `libsecret-1.so.0` is missing on this host.
- Manual simulator/device testing is still needed for:
  - actual button hold behavior,
  - haptic/vibration strength,
  - final visual readability on round AMOLED,
  - 5–10 minute stability run.
