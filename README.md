<div align="center">

<img src="screenshots/app_icon.webp" width="110" alt="Notes App icon" />

# Notes App

**A soft little place for your thoughts — a cloud-synced notes app built with Flutter, BLoC and Firebase.**

Write, colour, pin and search your notes. Sign in and they follow you to any phone, or just look around as a guest.

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white)
![BLoC](https://img.shields.io/badge/State-BLoC-8A2BE2)
![Firebase](https://img.shields.io/badge/Firebase-Auth%20%7C%20Firestore-FFCA28?logo=firebase&logoColor=black)
![Platform](https://img.shields.io/badge/Platform-Android-3DDC84?logo=android&logoColor=white)
![Version](https://img.shields.io/badge/version-1.0.0-blue)
![License](https://img.shields.io/badge/license-All%20rights%20reserved-red)

### [⬇️ Download the APK](apk/NotesApp-v1.0.0.apk)

</div>

---

## 📑 Contents

1. [Screenshots](#-screenshots)
2. [Features](#-features)
3. [Download & install the APK](#-download--install-the-apk)
4. [How to use the app](#-how-to-use-the-app)
5. [Tech stack](#-tech-stack)
6. [Build it from source](#-build-it-from-source)
7. [Project structure](#-project-structure)
8. [FAQ & troubleshooting](#-faq--troubleshooting)

---

## 📸 Screenshots

| Log in | Create an account | Your notes | Writing a note | Guest mode |
|:---:|:---:|:---:|:---:|:---:|
| <img src="screenshots/notes_app_1.webp" width="160" /> | <img src="screenshots/notes_app_2.webp" width="160" /> | <img src="screenshots/notes_app_3.webp" width="160" /> | <img src="screenshots/notes_app_4.webp" width="160" /> | <img src="screenshots/notes_app_5.webp" width="160" /> |

---

## ✨ Features

| | Feature | What it does |
|---|---|---|
| 🔐 | **Email account** | Register and log in with email & password; you stay signed in after closing the app |
| 👀 | **Guest mode** | Tap *Just looking around* to try the app without an account |
| ☁️ | **Cloud sync** | Notes are saved to Cloud Firestore and appear on any phone you sign in on |
| ✏️ | **Write & edit** | Give a note a title and write as much as you like — it saves when you go back |
| 🎨 | **Colours** | Pick a pastel colour for each note, or recolour several at once |
| 📌 | **Pin ("tape down")** | Pinned notes get a strip of washi tape and stay at the top |
| 🔍 | **Search** | Find any note instantly with *find a note…* |
| 🔲 | **Grid or list** | Switch between two columns *side by side* or *one at a time* |
| ☑️ | **Multi-select** | Long-press notes to pin, recolour or delete many at once |
| ↩️ | **Undo delete** | Swipe a note away and bring it back with **Undo** |
| 🖍️ | **Hand-drawn look** | Paper background, tilted sticker cards and doodled empty states |
| 🔒 | **Private** | Security rules let only you read and write your notes |

---

## 📲 Download & install the APK

> **Requirements:** an Android phone running **Android 7.0 (Nougat) or newer** and an internet connection to sign in.

### Step 1 — Download

- Open this repository on your phone and tap **[`apk/NotesApp-v1.0.0.apk`](apk/NotesApp-v1.0.0.apk)**, then tap **Download** (the ⬇️ "Download raw file" button on the right).
- Or download it on a computer and send it to your phone (USB cable, Google Drive, WhatsApp to yourself, etc.).

### Step 2 — Allow installs from your browser / file manager

Android blocks apps that don't come from the Play Store until you allow it once:

1. Open the downloaded file (from your **notifications** or the **Downloads** folder).
2. If you see *"For your security, your phone is not allowed to install unknown apps from this source"*, tap **Settings**.
3. Turn on **Allow from this source**, then press **Back**.

> On Xiaomi / Redmi / POCO phones this is under **Settings → Privacy protection → Special permissions → Install unknown apps**.
> On Samsung phones: **Settings → Apps → ⋮ → Special access → Install unknown apps**.

### Step 3 — Install

1. Tap **Install**.
2. If **Google Play Protect** shows *"App scanned / unknown developer"*, tap **More details → Install anyway**. This appears for any app that isn't on the Play Store.
3. Tap **Open** — Notes App is ready. 🎉

> **Updating:** installing a newer APK over the old one keeps your notes — they live in the cloud, not on the phone.

---

## 🧭 How to use the app

### 1. Create your account
Tap **New here? Make an account**, enter your email, a password and the password **once more**, then tap **Create my space**.
Next time, just enter your email and password and tap **Come on in**.

### 2. …or just look around
Tap **Just looking around** to use the app as a guest. A banner reminds you that **guest notes are not saved** — they disappear when you leave guest mode. Make an account to keep your notes.

### 3. Write a note
1. Tap the **✏️ write** button at the bottom right.
2. Type a title in **give it a name** and your text in **start writing…**
3. Tap the **📌 pin** icon at the top to tape it down, and choose a colour from the row of dots at the bottom.
4. Tap **←** to go back — the note is saved automatically.

### 4. Edit a note
Tap any note on the list to open it, change anything, and go back.

### 5. Find a note
Type in the **find a note…** box at the top. Tap **✕** to clear the search.

### 6. Change the layout
Tap the button next to the search box to switch between a **two-column grid** and a **one-at-a-time list**.

### 7. Work with several notes at once
**Long-press** a note to start picking. Tap more notes to add them, then use the bar at the top to:
- 📌 **Tape down / Untape** — pin or unpin them
- 🎨 **Recolour** — give them all one colour
- 🗑️ **Tuck away** — delete them

Tap **✕** (Done) to stop picking.

### 8. Delete a note
**Swipe** a note sideways, or open it and tap the 🗑️ icon. Changed your mind? Tap **Undo** on the message that pops up.

### 9. Log out
Tap your **profile circle** at the top right and choose **Log out**. Your notes stay safe in the cloud and will be there when you log back in.

---

## 🛠 Tech stack

| Layer | Technology |
|---|---|
| UI | **Flutter** (Material 3) with a custom paper theme and the bundled **Quicksand** font |
| State management | **flutter_bloc** (`AuthBloc`, `NotesBloc`) + `equatable` |
| Authentication | **Firebase Auth** — Email/Password |
| Database | **Cloud Firestore** — live updates, notes stored under `users/{uid}/notes` |
| Layout | `flutter_staggered_grid_view` for the masonry grid |
| Drawings | `CustomPainter` doodles for empty, error and no-results states |
| Security | Firestore **security rules** (`firestore.rules`) — owner-only access with field validation |
| Testing | `flutter_test` — BLoC unit tests and render tests for every screen |

**Architecture:** `UI → BLoC → Repository → Firestore / in-memory`. The blocs never touch Firebase directly, so they are unit-tested without an emulator; guest mode simply swaps in an in-memory repository.

---

## 🧑‍💻 Build it from source

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart 3.12+)
- Android Studio or VS Code with the Flutter extension
- An Android phone (USB debugging on) or an emulator

### Run in debug mode

```bash
git clone https://github.com/PoojaSolanki14/notes-app.git
cd notes-app
flutter pub get
flutter run
```

The Firebase client configuration (`android/app/google-services.json` and `lib/firebase_options.dart`) is included, so the app connects to the existing Firebase project out of the box.

### Useful commands

```bash
flutter analyze             # static analysis
flutter test                # run the unit & widget tests
flutter build apk --release # build an installable APK
```

The APK is created at `build/app/outputs/flutter-apk/app-release.apk`.

### Using your own Firebase project (optional)

1. Create a Firebase project and register an Android app with package name `com.example.notes_app`.
2. Run `flutterfire configure` to regenerate `firebase_options.dart` and `google-services.json`.
3. Enable **Email/Password** sign-in, create a Firestore database, then deploy the rules:
   ```bash
   firebase deploy --only firestore:rules
   ```

More technical notes — architecture details, the data model, the design language and the launcher-icon generator — are in **[docs/DEVELOPER_GUIDE.md](docs/DEVELOPER_GUIDE.md)**.

---

## 📁 Project structure

```
notes-app/
├── apk/                      # Ready-to-install release APK
├── screenshots/              # Images used in this README
├── lib/
│   ├── main.dart             # Entry point, Firebase init
│   ├── app.dart              # AuthGate: picks the screen and the matching repository
│   ├── blocs/
│   │   ├── auth/             # Login, register, guest, logout states
│   │   └── notes/            # Live note list, add / edit / delete / undo / pin / colour
│   ├── models/note.dart      # Note entity and Firestore mapping
│   ├── repositories/         # Auth, Firestore and in-memory (guest) storage
│   ├── screens/              # Login, register, notes list, note editor
│   ├── theme/                # Paper theme, typography, note colour palette
│   └── widgets/              # Sticker note card, doodles, colour picker, avatar…
├── assets/                   # Quicksand font and app icon
├── test/                     # BLoC and screen render tests
├── tool/make_icon.mjs        # Generates the launcher icon
├── firestore.rules           # Database security rules
└── docs/                     # Developer guide
```

---

## ❓ FAQ & troubleshooting

**"App not installed" error**
An older copy signed with a different key may already be installed. Uninstall the old Notes App first, then install again.

**Play Protect warns about the app**
This is normal for apps installed outside the Play Store. Tap **More details → Install anyway**.

**My guest notes disappeared**
Guest notes are never saved — that's what guest mode is for. Make an account to keep your notes.

**"Wrong password" or "email already in use"**
Check the spelling of your email. If you already have an account, use **Come on in** instead of making a new one.

**My notes aren't showing on my other phone**
Make sure you're logged in with the same email on both phones and that both are connected to the internet.

---

## 📜 License

**Copyright © 2026 Pooja Solanki. All rights reserved.**

You are welcome to **view** this code and **install the app** for personal use. You may **not** copy, modify, reuse, publish, sell or submit this project (or any part of it) as your own without written permission. See [LICENSE](LICENSE) for the full terms.

---

<div align="center">

Made with ❤️ using Flutter by **[Pooja Solanki](https://github.com/PoojaSolanki14)**

</div>
