import 'dart:typed_data';

void downloadPng(Uint8List bytes, {required String fileName}) {
  throw UnsupportedError(
    'PNG download is only wired for web. Provide a native save callback on this platform.',
  );
}
