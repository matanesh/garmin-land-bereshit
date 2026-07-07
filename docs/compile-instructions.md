# הוראות קימפול והעברה לשעון — LAND BERESHIT

## קבצי בניה מוכנים

הריפו כולל כבר את קבצי הבניה תחת `bin/`:

- `bin/LandBereshit.prg` — קובץ sideload/debug להרצה על שעון או סימולטור.
- `bin/LandBereshit.iq` — חבילת release ל־Connect IQ.

## קימפול מקומי על השרת

```bash
cd /root/garmin-land-bereshit
source tools/env.sh
monkeyc -o bin/LandBereshit.prg -f monkey.jungle -d fr165 -y "$CIQ_KEY" -w
```

בניית release:

```bash
cd /root/garmin-land-bereshit
source tools/env.sh
monkeyc -e -r -o bin/LandBereshit.iq -f monkey.jungle -y "$CIQ_KEY" -w
```

## הרצה בסימולטור Garmin

קודם מפעילים את הסימולטור:

```bash
source tools/env.sh
connectiq
```

ואז מטרמינל נוסף:

```bash
cd /root/garmin-land-bereshit
source tools/env.sh
monkeydo bin/LandBereshit.prg fr165
```

הערה: בשרת הלינוקס הנוכחי הסימולטור לא עולה בגלל ספרייה חסרה:

```text
libsecret-1.so.0
```

לכן בדיקה גרפית כרגע צריכה להתבצע בסימולטור Windows/macOS, אחרי התקנת הספרייה החסרה בלינוקס, או על שעון אמיתי.

## העברה לשעון אמיתי

1. חבר את Garmin Forerunner 165 למחשב ב־USB.
2. פתח את תיקיית השעון.
3. העתק את הקובץ:

```text
bin/LandBereshit.prg
```

לתיקייה בשעון:

```text
GARMIN/Apps/
```

4. נתק את השעון בצורה בטוחה.
5. פתח את האפליקציה LAND BERESHIT בשעון.

## בדיקה אחרי התקנה

- START מתחיל משחק.
- UP/DOWN מסובבים את הנחתת.
- START מפעיל מנוע/דחף.
- הדלק יורד בזמן דחף.
- נחיתה רכה על המשטח מצליחה.
- פגיעה מהירה/עקומה/מחוץ למשטח גורמת להתרסקות.

רשימת בדיקות מלאה נמצאת ב־`docs/manual-test-checklist.md`.
