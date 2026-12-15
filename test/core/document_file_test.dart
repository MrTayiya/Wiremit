import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit/core/document_file.dart';

Uint8List _bytes(List<int> start, {int length = 100}) {
  final data = Uint8List(length);
  for (var i = 0; i < start.length; i++) {
    data[i] = start[i];
  }
  return data;
}

void main() {
  const jpeg = [0xFF, 0xD8, 0xFF, 0xE0];
  const png = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];
  const pdf = [0x25, 0x50, 0x44, 0x46, 0x2D];

  test('accepts JPG, PNG and PDF', () {
    expect(checkDocumentFile(_bytes(jpeg)), isNull);
    expect(checkDocumentFile(_bytes(png)), isNull);
    expect(checkDocumentFile(_bytes(pdf)), isNull);
    expect(detectDocumentKind(_bytes(pdf)), DocumentFileKind.pdf);
  });

  test('accepts exactly 5 MB but not one byte more', () {
    expect(checkDocumentFile(_bytes(jpeg, length: maxDocumentBytes)), isNull);
    expect(
      checkDocumentFile(_bytes(jpeg, length: maxDocumentBytes + 1)),
      DocumentFileProblem.tooLarge,
    );
  });

  test('rejects empty and unsupported files', () {
    expect(checkDocumentFile(Uint8List(0)), DocumentFileProblem.empty);
    expect(
      checkDocumentFile(_bytes(const [0x50, 0x4B, 0x03, 0x04])),
      DocumentFileProblem.unsupportedType,
    );
  });

  test('a renamed file is judged by its content, not its name', () {
    // The bytes of a ZIP file, whatever it is called, are not an image.
    expect(
      detectDocumentKind(_bytes(const [0x50, 0x4B, 0x03, 0x04])),
      isNull,
    );
  });
}