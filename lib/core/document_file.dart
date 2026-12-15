import 'dart:typed_data';

const maxDocumentBytes = 5 * 1024 * 1024;

enum DocumentFileKind { jpeg, png, pdf }

enum DocumentFileProblem { empty, tooLarge, unsupportedType }

/// Works out the real type from the first bytes, not the file name.
DocumentFileKind? detectDocumentKind(Uint8List bytes) {
  bool startsWith(List<int> signature) {
    if (bytes.length < signature.length) return false;
    for (var i = 0; i < signature.length; i++) {
      if (bytes[i] != signature[i]) return false;
    }
    return true;
  }

  if (startsWith(const [0xFF, 0xD8, 0xFF])) return DocumentFileKind.jpeg;
  if (startsWith(const [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A])) {
    return DocumentFileKind.png;
  }
  if (startsWith(const [0x25, 0x50, 0x44, 0x46])) return DocumentFileKind.pdf;
  return null;
}

/// Returns null when the file is acceptable (JPG, PNG or PDF, up to 5 MB).
DocumentFileProblem? checkDocumentFile(Uint8List bytes) {
  if (bytes.isEmpty) return DocumentFileProblem.empty;
  if (bytes.length > maxDocumentBytes) return DocumentFileProblem.tooLarge;
  if (detectDocumentKind(bytes) == null) {
    return DocumentFileProblem.unsupportedType;
  }
  return null;
}

String documentProblemMessage(DocumentFileProblem problem) => switch (problem) {
      DocumentFileProblem.empty => 'That file is empty. Please choose another.',
      DocumentFileProblem.tooLarge =>
        'That file is larger than 5 MB. Please choose a smaller one.',
      DocumentFileProblem.unsupportedType =>
        'Please choose a JPG, PNG or PDF file.',
    };