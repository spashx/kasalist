// RQ-NFR-011 / RQ-NFR-006 / RQ-DSN-001
// The Android and Windows icons show the KasaList logo on the sage green of
// the design system.
// Generated with Claude Code

import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import 'package:flutins/core/theme/design_tokens.dart';

const String _resources = 'android/app/src/main/res';
const String _adaptiveIcon = '$_resources/mipmap-anydpi-v26/ic_launcher.xml';
const String _iconColour = '$_resources/values/ic_launcher_background.xml';
const String _windowsIcon = 'windows/runner/resources/app_icon.ico';
const Map<String, int> _androidSizes = {
  'mdpi': 48,
  'hdpi': 72,
  'xhdpi': 96,
  'xxhdpi': 144,
  'xxxhdpi': 192,
};
const Set<int> _windowsSizes = {16, 24, 32, 48, 64, 128, 256};
const int _icoCountOffset = 4;
const int _icoHeaderSize = 6;
const int _icoEntrySize = 16;

/// An ICO entry stores the width 256 as 0.
const int _icoFullSize = 256;

/// Position, as a fraction of the side, of a point of the plain background.
const double _backgroundPoint = 0.12;

/// Red, green and blue of the logo background -- RQ-DSN-001.
final int _logoRgb = GlobalTokens.colourSage600.toARGB32() & 0xFFFFFF;

/// Red, green and blue of the background of [icon].
/// RQ-NFR-011
int _backgroundRgb(img.Image icon) {
  final pixel = icon.getPixel(
    icon.width ~/ 2,
    (icon.height * _backgroundPoint).round(),
  );
  return pixel.r.toInt() << 16 | pixel.g.toInt() << 8 | pixel.b.toInt();
}

// RQ-NFR-011
void main() {
  for (final MapEntry(key: density, value: side) in _androidSizes.entries) {
    test('Given the $density Android icon, When it is read, Then it has the '
        'logo background and $side pixels', () {
      final icon = img.decodePng(
        File('$_resources/mipmap-$density/ic_launcher.png').readAsBytesSync(),
      )!;
      expect((icon.width, icon.height), (side, side));
      expect(_backgroundRgb(icon), _logoRgb);
    });
  }

  test('Given the Android adaptive icon, When it is read, Then it has a '
      'background of the design system, a foreground and a monochrome '
      'layer', () {
    final xml = File(_adaptiveIcon).readAsStringSync();
    expect(xml, contains('@color/ic_launcher_background'));
    expect(xml, contains('<foreground'));
    expect(xml, contains('<monochrome'));
    final colour = RegExp(
      '>#([0-9A-Fa-f]{6})<',
    ).firstMatch(File(_iconColour).readAsStringSync())!.group(1)!;
    expect(int.parse(colour, radix: 16), _logoRgb);
  });

  test('Given the Windows icon, When it is read, Then it holds every size '
      'with the logo background', () {
    final bytes = File(_windowsIcon).readAsBytesSync();
    final count = ByteData.sublistView(
      bytes,
    ).getUint16(_icoCountOffset, Endian.little);
    final sizes = {
      for (var i = 0; i < count; i++)
        switch (bytes[_icoHeaderSize + i * _icoEntrySize]) {
          0 => _icoFullSize,
          final width => width,
        },
    };
    expect(sizes, _windowsSizes);
    expect(_backgroundRgb(img.decodeIco(bytes)!), _logoRgb);
  });
}
