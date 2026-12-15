import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

/// Holds the one encryption key. The real version uses the Android Keystore
/// or iOS Keychain; tests use a plain in-memory one.
abstract interface class SecureKeyStore {
  Future<List<int>?> read();

  Future<void> write(List<int> key);
}

/// Keeps identity photos encrypted on disk (AES-256-GCM). Callers only see an
/// opaque id; the plain bytes exist only in memory, briefly.
class EncryptedImageVault {
    EncryptedImageVault({
    required this._keys,
    required this._directory,
  });
  final SecureKeyStore _keys;
  final Future<Directory> Function() _directory;
  final AesGcm _cipher = AesGcm.with256bits();

  static final _validId = RegExp(r'^[0-9a-f]{32}$');

  Future<SecretKey> _key() async {
    final stored = await _keys.read();
    if (stored != null) return SecretKey(stored);
    final created = await _cipher.newSecretKey();
    await _keys.write(await created.extractBytes());
    return created;
  }

  Future<File> _file(String id) async {
    if (!_validId.hasMatch(id)) throw ArgumentError('Invalid image id');
    final dir = await _directory();
    if (!await dir.exists()) await dir.create(recursive: true);
    return File('${dir.path}${Platform.pathSeparator}$id.enc');
  }

  String _newId() {
    final random = Random.secure();
    return List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }

  /// Encrypts [bytes] and returns the id to read or delete them later.
  Future<String> save(Uint8List bytes) async {
    final box = await _cipher.encrypt(bytes, secretKey: await _key());
    final id = _newId();
    await (await _file(id)).writeAsBytes(box.concatenation(), flush: true);
    return id;
  }

  Future<Uint8List> read(String id) async {
    final data = await (await _file(id)).readAsBytes();
    final box = SecretBox.fromConcatenation(
      data,
      nonceLength: _cipher.nonceLength,
      macLength: _cipher.macAlgorithm.macLength,
    );
    final plain = await _cipher.decrypt(box, secretKey: await _key());
    return Uint8List.fromList(plain);
  }

  Future<void> delete(String id) async {
    final file = await _file(id);
    if (await file.exists()) await file.delete();
  }

  Future<void> deleteAll() async {
    final dir = await _directory();
    if (await dir.exists()) await dir.delete(recursive: true);
  }
}