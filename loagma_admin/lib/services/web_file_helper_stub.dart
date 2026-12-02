import 'package:flutter/material.dart';

class WebFileHelper {
  static void openInNewTab(String url) {}

  static void triggerDownload(String url, String fileName) {}

  static Widget buildPdfIframePreview({
    required String url,
    required String viewId,
  }) {
    return const Center(
      child: Text('PDF preview is available in Flutter Web browsers.'),
    );
  }
}
