# Progree_SecureNotesApp 🔒

A cross-platform **Secure Notes** utility app built with **Flutter**, developed for **Task 2** of the **Progree App Development Internship**.

## ✨ Features

- 📝 Full **CRUD** — create, read, update, and delete notes
- 🔐 **AES-256 encrypted local storage** using Hive (`HiveAesCipher`) — notes are unreadable on disk without the encryption key
- 🔑 Encryption key generated once and stored in the platform's **secure storage** (iOS Keychain / Android Keystore via `flutter_secure_storage`) — never stored alongside the data itself
- 🔍 Live search across note titles and content
- 📱💻 **Responsive UI** — single-column list on phone-width screens, automatically switches to a 2–3 column grid on wider (tablet/desktop/web) screens
- 🗑️ Swipe-to-delete with confirmation snackbar
- 🎨 Clean, dark "vault" themed UI

## 🛠️ Tech Stack

- **Flutter** (Dart)
- `hive` / `hive_flutter` — encrypted local NoSQL database
- `flutter_secure_storage` — secure key storage
- `uuid` — unique note IDs
- `google_fonts`, `intl` — UI polish

## 🔒 How the encryption works

1. On first launch, the app generates a random 256-bit AES key using `Hive.generateSecureKey()`.
2. That key is saved in the device's secure storage (Keychain/Keystore) — never written to the same file as the notes.
3. Every note is stored inside a Hive box opened with `encryptionCipher: HiveAesCipher(key)`, so the note data on disk is fully encrypted.
4. On subsequent launches, the existing key is retrieved from secure storage to unlock the same encrypted box.

## 📂 Project Structure

```
lib/
├── main.dart                       # App entry point, async storage init
├── models/
│   └── note.dart                   # Note data model
├── services/
│   └── secure_notes_storage.dart   # AES key handling + encrypted Hive CRUD
├── theme/
│   └── app_theme.dart              # Dark "vault" design tokens
├── screens/
│   ├── notes_list_screen.dart      # Responsive list/grid, search, CRUD
│   └── add_edit_note_screen.dart   # Create/edit form
└── widgets/
    └── note_card.dart              # Note preview card
```

## 🚀 Getting Started

1. Make sure you have [Flutter installed](https://docs.flutter.dev/get-started/install).
2. Clone this repository and navigate into it.
3. Install dependencies:
   ```bash
   flutter pub get
   ```
4. Run the app:
   ```bash
   flutter run
   ```
   Or, to run in Chrome:
   ```bash
   flutter config --enable-web
   flutter create .
   flutter pub get
   flutter run -d chrome
   ```

## 🎓 About

This project was built for **Task 2: Cross-Platform Utility Application with Encrypted Local Storage** under the **App Development** track of the **Progree Remote Internship Program**.

---

#progree #flutter #appdevelopment #mobileapps
