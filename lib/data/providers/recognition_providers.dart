// RQ-OCR-001 / RQ-OCR-002 / RQ-OCR-003 / RQ-OCR-007 / RQ-OCR-012 / DEC-OCR-003 / DEC-OCR-009
// Riverpod providers binding the recognition services by platform.
// Generated with Claude Code

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/recognition/recognition_languages.dart';
import '../../domain/services/barcode_reading_service.dart';
import '../../domain/services/text_recognition_service.dart';
import '../recognition/barcode_engine.dart';
import '../recognition/ml_kit_barcode_reading_service.dart';
import '../recognition/ml_kit_text_recognition_service.dart';
import '../recognition/pdf_page_rasteriser.dart';
import '../recognition/text_recognition_engine.dart';
import '../recognition/unavailable_recognition_services.dart';

part 'recognition_providers.g.dart';

/// Text recognition service: ML Kit on Android, unavailable elsewhere --
/// RQ-OCR-007 / DEC-OCR-003.
@Riverpod(keepAlive: true)
TextRecognitionService textRecognitionService(Ref ref) {
  if (!Platform.isAndroid) return const UnavailableTextRecognitionService();
  final engine = MlKitTextRecognitionEngine();
  ref.onDispose(engine.close);
  return MlKitTextRecognitionService(
    engine: engine,
    rasteriser: PdfxPageRasteriser(),
  );
}

/// Barcode reading service: ML Kit on Android, unavailable elsewhere --
/// RQ-OCR-003 / RQ-OCR-007 / DEC-OCR-003.
@Riverpod(keepAlive: true)
BarcodeReadingService barcodeReadingService(Ref ref) {
  if (!Platform.isAndroid) return const UnavailableBarcodeReadingService();
  final engine = MlKitBarcodeEngine();
  ref.onDispose(engine.close);
  return MlKitBarcodeReadingService(engine);
}

/// Registered recognition languages, read by the settings screen and the
/// review; tests override it -- RQ-OCR-012 / DEC-OCR-009.
@Riverpod(keepAlive: true)
RecognitionLanguages recognitionLanguages(Ref ref) =>
    RecognitionLanguages.standard;
