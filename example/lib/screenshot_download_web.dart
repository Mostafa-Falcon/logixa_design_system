// Web download implementation for example app gallery.
// ignore_for_file: deprecated_member_use, avoid_web_libraries_in_flutter, cascade_invocations

import 'dart:html' as html;
import 'dart:typed_data';

void downloadPng(Uint8List bytes, {required String fileName}) {
  final blob = html.Blob(<Object>[bytes], 'image/png');
  final url = html.Url.createObjectUrlFromBlob(blob);
  final anchor = html.AnchorElement(href: url)
    ..download = fileName
    ..style.display = 'none';
  html.document.body?.children.add(anchor);
  anchor.click();
  anchor.remove();
  Future<void>.delayed(const Duration(seconds: 1), () {
    html.Url.revokeObjectUrl(url);
  });
}
