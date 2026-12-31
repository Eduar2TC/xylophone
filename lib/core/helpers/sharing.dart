import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:share_plus/share_plus.dart';

/// Abre el menú de compartir del teléfono.
class Sharing {
  /// Permite sustituir el menú del teléfono en los tests.
  @visibleForTesting
  static Future<void> Function(ShareParams params) share =
      SharePlus.instance.share;

  /// [origin] es la zona desde la que se abre el menú en un iPad.
  static Future<void> sharePng(
    Uint8List png, {
    required String fileName,
    required String text,
    Rect? origin,
  }) =>
      share(ShareParams(
        files: [XFile.fromData(png, mimeType: 'image/png')],
        fileNameOverrides: [fileName],
        text: text,
        sharePositionOrigin: origin,
      ));
}
