import 'dart:convert';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class DatabaseKeyStore {
  Future<List<int>> loadOrCreate();
}

class SecureDatabaseKeyStore implements DatabaseKeyStore {
  const new(this._storage);

  static const _entry = 'brick_remote.database_key.v1';
  static const _keyLength = 32;

  final FlutterSecureStorage _storage;

  @override
  Future<List<int>> loadOrCreate() async {
    final stored = await _storage.read(key: _entry);
    if (stored != null) return base64Decode(stored);
    final random = Random.secure();
    final key = List<int>.generate(_keyLength, (_) => random.nextInt(256));
    await _storage.write(key: _entry, value: base64Encode(key));
    return key;
  }
}
