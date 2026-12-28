import 'dart:typed_data';

import 'package:logixa_design_system_example/screenshot_download_stub.dart'
    if (dart.library.html) 'screenshot_download_web.dart'
    as platform;

/// Downloads a PNG in web builds. Other platforms can wire their own save
/// callback through `showLxScreenshotShareSheet`.
void downloadPng(
  Uint8List bytes, {
  String fileName = 'logixa-component-preview.png',
}) {
  platform.downloadPng(bytes, fileName: fileName);
}
