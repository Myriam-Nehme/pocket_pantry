# PocketPantry

**Myriam Nehme · Student ID 202303601**
GIN528 Mobile Programming, Final Exam Part 1 (take-home)

PocketPantry records the food you have at home and shows what expires soon, so you use it in time.

## My three rules

| Rule | How I got it from my ID (202303601) | My value |
|---|---|---|
| A. Soon threshold | Last digit is **1** → table: 1 or 6 → 3 days | **3 days** |
| B. Sort order | Second-to-last digit is **0** → even | **By expiry date** (fewest days left first; same days left → A–Z by name) |
| C. Extra field | 2+0+2+3+0+3+6+0+1 = **17**; 17 ÷ 3 = 5 remainder **2** | **Quantity and unit** (whole number > 0; unit pcs, kg or L; shown as e.g. `2 kg`) |

Status: `daysLeft < 0` → **Expired** (red) · `0 to 3` → **Soon** (orange) · `above 3` → **OK** (green).

## Framework

**Flutter (Dart).** I chose it because we used it in the course labs, it builds an Android APK and an iOS app from one code base, and its built-in Material widgets (forms, validators, date picker, dialogs) cover everything this app needs.

Packages: `http` (barcode lookup) and `shared_preferences` (saving the items on the phone).

## Project structure

| File | What it contains |
|---|---|
| `lib/main.dart` | Starts the app, theme |
| `lib/pantry.dart` | My rules, the `Item` class, status rule, days text, sort rule, saving/loading, barcode lookup, status colors and label |
| `lib/list_screen.dart` | List screen: title with count, summary, sorted rows, empty message, Add button |
| `lib/form_screen.dart` | Add / Edit form: validation, date picker, quantity + unit, barcode Look up |
| `lib/detail_screen.dart` | Detail screen: all fields, Edit, Delete with confirmation dialog |
| `test/rules_test.dart` | Tests for the status rule and the sort rule |

## How to run the app

```
flutter pub get
flutter run
```
Run it on an Android phone (USB debugging on) or an Android emulator.

To build the APK: `flutter build apk --release` → `build/app/outputs/flutter-apk/app-release.apk`

## How to run the tests

```
flutter test
```
The tests check: −1 → Expired, 0 → Soon, 3 (my threshold) → Soon, 4 (threshold + 1) → OK, calendar days ignore the hour, sort by days left, and the A–Z tie-break.

## Screenshots

| List | Add / Edit | Detail | Delete dialog |
|---|---|---|---|
| ![List](screenshots/list.png) | ![Form](screenshots/form.png) | ![Detail](screenshots/detail.png) | ![Delete](screenshots/delete.png) |

![Empty pantry](screenshots/empty.png)

## One thing I would improve

Scan the barcode with the phone camera instead of typing it, and send a notification the day an item becomes **Soon**.
