import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit/core/image_vault.dart';

class _MemoryKeyStore implements SecureKeyStore {
  List<int>? key;

  @override
  Future<List<int>?> read() async => key;

  @override
  Future<void> write(List<int> key) async => this.key = key;
}

void main() {
  late Directory folder;
  late _MemoryKeyStore keys;
  late EncryptedImageVault vault;

  // A recognisable "photo" so we can look for it in the stored file.
  final photo = Uint8List.fromList(
    [for (var i = 0; i < 200; i++) 65 + (i % 26)],
  );

  setUp(() {
    folder = Directory.systemTemp.createTempSync('wm_vault_test');
    keys = _MemoryKeyStore();
    vault = EncryptedImageVault(keys: keys, directory: () async => folder);
  });

  tearDown(() {
    if (folder.existsSync()) folder.deleteSync(recursive: true);
  });

  test('saves encrypted and reads back the same bytes', () async {
    final id = await vault.save(photo);
    expect(await vault.read(id), photo);
  });

  test('the file on disk does not contain the photo', () async {
    final id = await vault.save(photo);
    final onDisk = File('${folder.path}${Platform.pathSeparator}$id.enc')
        .readAsBytesSync();

    expect(onDisk.length, greaterThan(photo.length));
    expect(String.fromCharCodes(onDisk).contains('ABCDEFGHIJ'), isFalse);
  });

  test('a changed file is rejected instead of read', () async {
    final id = await vault.save(photo);
    final file = File('${folder.path}${Platform.pathSeparator}$id.enc');
    final data = file.readAsBytesSync();
    data[data.length ~/ 2] ^= 0xFF;
    file.writeAsBytesSync(data);

    await expectLater(vault.read(id), throwsA(anything));
  });

  test('the key is created once and reused', () async {
    final id = await vault.save(photo);
    final firstKey = List.of(keys.key!);

    final other = EncryptedImageVault(keys: keys, directory: () async => folder);
    expect(await other.read(id), photo);
    expect(keys.key, firstKey);
  });

  test('delete removes one image and deleteAll removes the rest', () async {
    final first = await vault.save(photo);
    final second = await vault.save(photo);

    await vault.delete(first);
    await expectLater(vault.read(first), throwsA(anything));
    expect(await vault.read(second), photo);

    await vault.deleteAll();
    expect(folder.existsSync(), isFalse);
  });

  test('rejects ids that could point outside the folder', () async {
    await expectLater(vault.read('../secret'), throwsArgumentError);
  });
}