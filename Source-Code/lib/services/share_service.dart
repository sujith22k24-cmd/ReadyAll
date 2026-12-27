import 'package:flutter/services.dart';

/// Handles copying and sharing formatted emergency summaries.
class ShareService {
  const ShareService();

  Future<void> copyToClipboard(String text) {
    return Clipboard.setData(ClipboardData(text: text));
  }
}
