# Notes App

A simple notes app in Flutter backed by Firebase: register or log in with an email and password, then add,
edit, and delete notes that sync to Cloud Firestore. A guest mode lets you try the app without an account —
guest notes live in memory only and are **not** saved.

Firebase project: **notes-app-20260814**

## Architecture

```
UI (screens/widgets)  →  BLoC (events/states)  →  Repository  →  Firestore / in-memory
```

Blocs never touch the Firebase SDK, which keeps them unit-testable without an emulator.

| Path | Role |
| --- | --- |
| `lib/models/note.dart` | The `Note` entity and its Firestore mapping |
| `lib/repositories/auth_repository.dart` | Wraps `FirebaseAuth`; turns error codes into readable messages |
| `lib/repositories/notes_repository.dart` | Storage contract |
| `lib/repositories/firestore_notes_repository.dart` | Real storage for signed-in users |
| `lib/repositories/memory_notes_repository.dart` | Guest storage — discarded on exit |
| `lib/blocs/auth/` | Session state: unknown → authenticated / guest / unauthenticated |
| `lib/blocs/notes/` | Live note list plus add / edit / delete / undo |
| `lib/app.dart` | `AuthGate` picks the screen *and* the matching repository |

**Guest mode has no Firebase account.** It is a local auth state, so no anonymous users pile up in the
project. Because `authStateChanges` keeps reporting `null` for a guest, `AuthBloc` deliberately ignores that
`null` while in `AuthGuest` — otherwise a guest would be bounced straight back to the login screen.

## Data model

`users/{uid}/notes/{noteId}` — `title`, `body`, `createdAt`, `updatedAt` (both server timestamps).
The database lives in **asia-south1** (Mumbai); a Firestore location is permanent once chosen.

Nesting notes under their owner makes the security rule a single uid comparison and lets the
`orderBy('updatedAt', descending: true)` list query run without a composite index.

## Running it

```bash
flutter pub get
flutter run          # pick an Android device or emulator
```

No emulator on this machine yet? `flutter emulators --create --name notes_test` then
`flutter emulators --launch notes_test`.

## Checks

```bash
flutter analyze
flutter test
```

### End-to-end checklist

1. Register an account → lands on an empty notes list.
2. Add a note → appears instantly; the document shows up under `users/{uid}/notes` in the console.
3. Edit it → text and timestamp both change.
4. Swipe left to delete → gone; **Undo** brings it back.
5. Log out, log back in → notes are still there.
6. Kill and relaunch while logged in → straight to the list, still signed in.
7. Continue as guest → banner shows → add a note → leave → return as guest → list is empty.
8. Wrong password / duplicate email → readable message, no crash.

## Look and feel

The visual language is defined in `lib/theme/` and deliberately isn't Material's default look:
cream paper surfaces instead of grey, oversized corner radii, and soft coloured shadows in place of
tonal elevation. Quicksand (bundled, OFL) is a variable font, so weights come from its `wght` axis
via `AppTypography.style` rather than from separate weight files.

Two ideas carry most of the personality:

- **Notes are paper stickers.** Each card sits inside a thick paper border and is dropped at a small
  angle. The angle is derived from the note id (`tiltFor`), so the scatter is stable across rebuilds
  instead of twitching every frame.
- **Pinning is physical, not iconographic.** A pinned note loses its tilt and gains a strip of washi
  tape with torn edges. You can tell what's pinned from across the room, without reading an icon.

Empty, error and no-results states are hand-drawn with `CustomPainter` (`lib/widgets/doodles.dart`)
from a shared kit — rounded paper shapes, a two-dot-and-arc face, four-point sparkles — which is what
makes them read as one family rather than stock iconography.

`test/screens_render_test.dart` renders every screen at phone size and asserts nothing throws, which
is what catches a layout overflow on a narrow screen.

> Note for that suite: don't `addTearDown(bloc.close)` for a bloc with a live `emit.forEach`
> subscription. Awaiting `close()` on a never-ending stream deadlocks inside the fake-async zone
> `testWidgets` runs in, and the test hangs rather than failing.

## Launcher icon

The icon is generated, not hand-drawn. `tool/make_icon.mjs` draws it with plain
Node — shapes evaluated per pixel with 4×4 supersampling, encoded as PNG via `zlib` — so
there is no image-library dependency and the art is reproducible.

```bash
node tool/make_icon.mjs assets/icon   # redraw the source PNGs
dart run flutter_launcher_icons       # fan out to Android + iOS resources
```

Edit the script rather than the PNGs. Two layers are produced: `icon.png` (indigo plate,
used for iOS and legacy Android) and `icon_foreground.png` (transparent, for Android's
adaptive icon). The foreground is drawn near full-bleed on purpose — `flutter_launcher_icons`
wraps it in a 16% inset, and that is what lands it inside the adaptive safe zone.

## Deploying rules

```bash
firebase deploy --only firestore:rules --project notes-app-20260814
```

## iOS

`ios/` is configured (bundle id `com.example.notesApp`, `GoogleService-Info.plist` in place, deployment target
15.0 for the Firebase SDK), but it cannot be built on Windows. On a Mac run `pod install` in `ios/` and build
from there.
