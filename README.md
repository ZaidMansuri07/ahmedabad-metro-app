# 🚇 Ahmedabad Metro App (આપણી મેટ્રો)

A Flutter mobile app for **Ahmedabad Metro** riders. Sign in with an email OTP, plan a trip across both lines, book a QR ticket, see live train timing and track your own travel impact.

The backend is a **Google Sheets database** behind a **Google Apps Script** web API, so the project needs no paid server.

> **Student project.** This app was built for academic purposes. It is **not** affiliated with or endorsed by Gujarat Metro Rail Corporation (GMRC). Payments are **simulated (demo mode)**: no real money is ever charged.

---

## 📱 Screenshots

| Sign in | Dashboard (live status) | Journey planner | Book ticket |
|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/sign_in.png" width="200"> | <img src="docs/screenshots/dashboard.png" width="200"> | <img src="docs/screenshots/journey_planner.png" width="200"> | <img src="docs/screenshots/book_ticket.png" width="200"> |

| Payment (demo) | QR ticket | Trip insights | Metro map |
|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/payment.png" width="200"> | <img src="docs/screenshots/qr_ticket.png" width="200"> | <img src="docs/screenshots/trip_insights.png" width="200"> | <img src="docs/screenshots/metro_map.png" width="200"> |

---

## ⬇️ Download and install on an Android phone

1. Open the **[Releases](../../releases)** page and download `AhmedabadMetro.apk`. It works on almost every phone from the last 6–7 years (arm64). If a very old phone says *"App not installed"*, use `AhmedabadMetro-old-phones.apk` instead.
2. Open the downloaded file on the phone. If Android asks, allow **Install unknown apps** for your browser or file manager.
3. Tap **Install**. If Play Protect warns you, tap **More details → Install anyway**. It warns because the app is not from the Play Store.
4. Open **Ahmedabad Metro**, enter your email, and type in the 4-digit OTP you receive by mail.

---

## ✨ Features

### Core
- **Email OTP login.** A 4-digit code is emailed from the backend. It is valid for 10 minutes, works once, and only the latest code counts.
- **Remembered login.** You stay signed in after closing the app until you tap **SignOut**.
- **Ticket booking.** Single, Return or Group journeys between any two stations, for 1 or more passengers.
- **Demo payment flow.** UPI, card, net banking and wallet screens with a non-payable demo QR. It ends on the ticket screen.
- **QR tickets.** Active and past trips are listed, and each ticket has a scannable QR code with its Ticket ID (for example `GMRC79746`).
- **Fare enquiry**, **station list** (31 stations), **timetable**, **metro map**, **help**, **settings** and **profile** (edit details, account deletion).

### 🆕 Added by us (not in the official app)
| Feature | What it does |
|---|---|
| **Smart Journey Planner** | Works out the real route between any two stations. If the trip needs both lines, it tells you to **change at Old High Court** and shows the direction ("towards Thaltej Gam"), the number of stops, the distance in km, an estimated travel time and the fare. |
| **Live Metro Status** | A dashboard card, refreshed every 30 s, showing the next train on each line, a warning when the last train is within 60 minutes, and a crowd estimate (peak hours are weekdays 8–11 AM and 5–8 PM). |
| **My Trip Insights** | Uses your booking history from Google Sheets to show tickets booked, passenger trips, money spent, km travelled, your favourite route and the **CO₂ you saved** compared with travelling by car (plus the number of trees that would absorb the same amount). |

---

## 🧭 How the route, fare and timing logic works

- **Lines.** East-West Line (Vastral Gam ↔ Thaltej Gam) and North-South Line (APMC ↔ Motera Stadium). The two lines meet at **Old High Court**, the interchange.
- **Route.** If both stations are on the same line, the trip is direct. Otherwise it is split into two legs that meet at Old High Court.
- **Travel time** = stops × 2.2 min, plus 6 min if you change lines.
- **Fare slabs** (by route distance):

  | Distance | Fare |
  |---|---|
  | ≤ 2.5 km | ₹5 |
  | ≤ 5 km | ₹10 |
  | ≤ 12 km | ₹15 |
  | ≤ 18 km | ₹20 |
  | ≤ 25 km | ₹25 |
  | > 25 km | ₹30 |

  A Return ticket costs 1.8 × the single fare. Group fare = fare × passengers.
- **Next train** is calculated from the first-train time and frequency in the `Timetable` sheet, with built-in defaults if the sheet can't be reached.
- **CO₂ saved** = km × (0.17 − 0.03) kg, using car 0.17 kg/km and metro 0.03 kg/km per passenger. One tree absorbs about 21 kg per year.

---

## 🏗️ Architecture

```
┌──────────────────────┐   HTTPS GET ?action=...   ┌───────────────────────────┐
│  Flutter app (Dart)  │ ────────────────────────▶ │ Google Apps Script web app│
│  lib/api_service.dart│ ◀──────── JSON ────────── │        (Code.gs)          │
└──────────────────────┘                           └────────────┬──────────────┘
         │ shared_preferences                                    │ SpreadsheetApp / MailApp
         ▼ (remembered login)                                    ▼
   Phone storage                                   Google Sheet: Users · OTPs · Bookings
                                                   · Stations · Fares · Timetable
```

### Tech stack
- **Flutter 3.44 / Dart 3.12**, Material 3
- Packages: `http`, `qr_flutter`, `shared_preferences`, `permission_handler`, `cupertino_icons`
- **Google Apps Script** (JavaScript) as a serverless REST-style API
- **Google Sheets** as the database
- **MailApp / GmailApp** for OTP emails

### API actions (`Code.gs`)
| `action` | Parameters | Purpose |
|---|---|---|
| `send_otp` | `email` | Generates and emails a 4-digit OTP |
| `verify_otp` | `email`, `otp`, `name` | Checks the latest OTP (expiry, already used, wrong code) and creates the user |
| `book_ticket` | ticket fields | Saves a booking row |
| `get_tickets` | `email` | Returns that user's bookings |
| `get_stations` | none | Station list |
| `get_fares` | `fromStation`, `toStation`, `journeyType` | Fare lookup |
| `get_timetable` | none | First/last train and frequencies |
| `update_profile` | profile fields | Updates the user row |
| `delete_account` | `email` | Deletes the account |

### Google Sheet tabs
| Tab | Columns |
|---|---|
| Users | Name, Email, Mobile, CreatedAt, Status |
| OTPs | Email, OTP, Timestamp, Verified |
| Bookings | TicketID, UserEmail, FromStation, ToStation, Passengers, Amount, JourneyType, Timestamp, Status |
| Stations | StationID, StationName, Line, Sequence, DistanceKM, IsInterchange |
| Fares | FromStation, ToStation, BaseFare, ReturnFare |
| Timetable | Line, DayType, FirstTrain, LastTrain, PeakFrequency, OffPeakFrequency |

---

## 📂 Project structure

```
lib/
├── main.dart                 App entry, theme
├── splash.dart               Splash screen + restores saved login
├── signin.dart, otp_verify.dart   Email OTP login
├── main_navigator.dart       Bottom tabs (Home · Book Ticket · View Ticket)
├── dashboard.dart            Home grid + Live Status card
├── live_status_card.dart     🆕 Next train / last train / crowd
├── journey_planner.dart      🆕 Route planner UI
├── route_service.dart        🆕 Route, interchange, distance, time logic
├── train_status_service.dart 🆕 Timetable parsing, next train, peak/crowd
├── trip_insights.dart        🆕 Travel stats + CO₂ saved
├── book_ticket.dart, payment_screen.dart, view_tickets.dart
├── fare_enquiry.dart, station_list.dart, timetable.dart, metro_map.dart
├── profile.dart, settings.dart, help.dart
├── app_state.dart            Global state, stations data, fare rules, session storage
├── api_service.dart          All calls to the Apps Script API
├── models.dart, colors.dart
test/
├── features_test.dart        Route, fare, train status, crowd, insights tests
└── widget_test.dart          Journey planner widget test
Code.gs                       Google Apps Script backend
```

---

## 🛠️ Run it yourself

### 1. Backend (Google Sheets + Apps Script)
1. Create a new Google Sheet and open **Extensions → Apps Script**.
2. Paste the contents of [`Code.gs`](Code.gs) and save.
3. Run `setupDatabaseSheets` once. It creates all 6 tabs with their headers and fills in the stations, fares and timetable. Allow the permissions it asks for.
4. (Optional) Run `testEmailPermission` to check that the script can send email.
5. Go to **Deploy → New deployment → Web app**, with *Execute as:* **Me** and *Who has access:* **Anyone**. Copy the `/exec` URL.
6. Paste that URL into `globalAppsScriptUrl` in [`lib/api_service.dart`](lib/api_service.dart).
7. After changing `Code.gs` later, use **Deploy → Manage deployments → Edit → New version**, so the URL stays the same.

### 2. App
```bash
flutter pub get
flutter run                 # on an emulator or connected phone
flutter test                # run the 10 automated tests
flutter analyze             # static analysis
```

### 3. Build the APK
```bash
flutter build apk --release --split-per-abi
# output: build/app/outputs/flutter-apk/app-arm64-v8a-release.apk (phones)
```

---

## ✅ Testing

- **10 automated tests** cover direct and interchange routes, distance, fare slabs, Return fare, next train and closed hours, crowd level, trip insights math, and the journey planner widget.
- **End-to-end on an Android 11 emulator** with a real email OTP login, booking, Google Sheets sync, QR ticket, trip insights, and remembered login / sign out.
- **Bugs found and fixed:**
  - Cross-line fares were calculated as 0 km.
  - Missing `INTERNET` permission in release builds.
  - Launcher icons were WebP files named `.png`, which broke release builds.
  - ListTile ink errors on Profile, Payment, Help and Settings.
  - A wrong screen title.
  - Payment returned to Home instead of opening the ticket.
  - The payment QR pointed to a real-looking UPI ID; it is now a non-payable demo code.

---

## 🚧 Limitations and future scope

- Payment is a **demo**: a real gateway (Razorpay/UPI intent) would be the next step.
- Train timing is **schedule-based**, not live GPS.
- Google Apps Script has daily email quotas and some latency, so a production app would use a proper backend (Firebase/Node + DB).
- Future work:
  - Gujarati/Hindi UI translations
  - Push notifications for the last train
  - Ticket validation at gates
  - An admin dashboard
  - A Metro card recharge

---

## 👥 Team

| Name | Role |
|---|---|
| [Member 1] | |
| [Member 2] | |
| [Member 3] | |

---

## ⚖️ Disclaimer

This is an educational project. "Ahmedabad Metro", "Gujarat Metro" and the related logos belong to Gujarat Metro Rail Corporation (GMRC) Ltd., and are used here only to show the app's context. No real tickets are issued and no real payments are taken.
