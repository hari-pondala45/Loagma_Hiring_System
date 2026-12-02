import 'dart:ui_web' as ui_web;
import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

class WebFileHelper {
  static final Set<String> _registeredViewTypes = <String>{};

  static void openInNewTab(String url) {
    web.window.open(url, '_blank');
  }

  static void triggerDownload(String url, String fileName) {
    final anchor = web.document.createElement('a') as web.HTMLAnchorElement
      ..href = url
      ..download = fileName
      ..target = '_blank'
      ..style.display = 'none';
    web.document.body?.appendChild(anchor);
    anchor.click();
    anchor.remove();
  }

  static Widget buildPdfIframePreview({
    required String url,
    required String viewId,
  }) {
    final viewType = 'loagma-pdf-preview-$viewId';
    if (!_registeredViewTypes.contains(viewType)) {
      _registeredViewTypes.add(viewType);
      ui_web.platformViewRegistry.registerViewFactory(
        viewType,
        (int _) {
          final iframe = web.document.createElement('iframe')
              as web.HTMLIFrameElement
            ..src = url
            ..style.border = 'none'
            ..style.width = '100%'
            ..style.height = '100%';
          return iframe;
        },
      );
    }

    return HtmlElementView(viewType: viewType);
  }
}
