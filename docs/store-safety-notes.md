# Store Safety Notes — LAND BERESHIT

## Recommended app name

Primary: **LAND BERESHIT**

Fallback store-safe name if review/legal concerns arise: **Tiny Moon Lander**

## IP / branding safety

- This project is an original lunar landing game inspired by the broad lunar-lander genre.
- It does **not** use Atari’s `Lunar Lander` title, official branding, screenshots, logos, exact vector graphics, or assets.
- It does **not** use official SpaceIL, IAI, NASA, mission, or agency logos/assets.
- The small blue/white/gold theme is an original visual homage, not an official mission identity.
- Launcher icon is original simple SVG art generated for this project.

## Permissions

Current manifest uses no permissions:

```xml
<iq:permissions/>
```

No network, sensors, position, health, contacts, or personal-data permissions are requested.

## Data/privacy

- Stores only a local high score using `Toybox.Application.Storage`.
- No personal data is collected.
- No data leaves the device.
- No analytics, ads, accounts, or external services.

## Store readiness gaps

Before submission:

- Manually test on the Forerunner 165 simulator or real device.
- Confirm button hold behavior and haptic feel on real hardware.
- Capture real 390×390 screenshots.
- Consider using fallback name **Tiny Moon Lander** if `Bereshit` raises store-review concerns.
- Add localized store description and short privacy statement.
