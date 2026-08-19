import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/note.dart';

/// Handles all persistence for the app: generating/retrieving a secret
/// AES-256 encryption key from the platform's secure storage (Keychain
/// on iOS, Keystore on Android), then using that key to open an
/// AES-encrypted Hive box. Every note written to disk is encrypted —
/// not just access-controlled, but genuinely unreadable without the key.
class SecureNotesStorage {
  static const _secureStorage = FlutterSecureStorage();
  static const _encryptionKeyName = 'notes_encryption_key';
  static const _boxName = 'secure_notes_box';

  static Box<Map>? _box;

  /// Must be called once, before runApp(), so the encrypted box is
  /// ready by the time any screen tries to read/write notes.
  static Future<void> init() async {
    await Hive.initFlutter();

    final keyBytes = await _getOrCreateEncryptionKey();
    _box = await Hive.openBox<Map>(
      _boxName,
      encryptionCipher: HiveAesCipher(keyBytes),
    );
  }

  /// Retrieves the existing AES key from secure storage, or generates
  /// a brand-new random 256-bit key on first launch and persists it.
  static Future<List<int>> _getOrCreateEncryptionKey() async {
    final existing = await _secureStorage.read(key: _encryptionKeyName);
    if (existing != null) {
      return base64Decode(existing).toList();
    }

    final newKey = Hive.generateSecureKey();
    await _secureStorage.write(
      key: _encryptionKeyName,
      value: base64Encode(newKey),
    );
    return newKey;
  }

  static Box<Map> get _requireBox {
    final box = _box;
    if (box == null) {
      throw StateError(
        'SecureNotesStorage.init() must be called before use.',
      );
    }
    return box;
  }

  static List<Note> getAllNotes() {
    return _requireBox.values
        .map((map) => Note.fromMap(map))
        .toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  static Future<void> saveNote(Note note) async {
    await _requireBox.put(note.id, note.toMap());
  }

  static Future<void> deleteNote(String id) async {
    await _requireBox.delete(id);
  }
}
