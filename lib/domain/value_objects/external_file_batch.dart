// RQ-MED-013 / RQ-MED-014 / DEC-MED-016 / RQ-MED-007
// Classification of files coming from outside the item form (Android share,
// Windows drop) into photos and documents.
// Pure Dart -- no dependency on Flutter, Drift, or Riverpod.
// Generated with Claude Code

/// Which files an intake channel accepts -- RQ-MED-013 / RQ-MED-014 / DEC-MED-016.
enum ExternalFileIntakePolicy {
  /// Android share: images become photos, PDF files documents, the rest is
  /// ignored (RQ-MED-013).
  share,

  /// Windows drop: images become photos, any other file a document
  /// (RQ-MED-014).
  drop,
}

/// Paths of external files split into photos and documents --
/// RQ-MED-013 / RQ-MED-014 / DEC-MED-016.
class ExternalFileBatch {
  const ExternalFileBatch({
    required this.photoPaths,
    required this.documentPaths,
    this.ignoredCount = 0,
  });

  /// Classifies [paths] by file extension under [policy] --
  /// RQ-MED-013 / RQ-MED-014 / DEC-MED-016.
  factory ExternalFileBatch.classify(
    Iterable<String> paths,
    ExternalFileIntakePolicy policy,
  ) {
    final photos = <String>[];
    final documents = <String>[];
    var ignored = 0;
    for (final path in paths) {
      final extension = _extensionOf(path);
      if (imageExtensions.contains(extension) ||
          undecodableImageExtensions.contains(extension)) {
        photos.add(path);
      } else if (policy == ExternalFileIntakePolicy.drop ||
          extension == pdfExtension) {
        documents.add(path);
      } else {
        ignored++;
      }
    }
    return ExternalFileBatch(
      photoPaths: List.unmodifiable(photos),
      documentPaths: List.unmodifiable(documents),
      ignoredCount: ignored,
    );
  }

  /// Image extensions decoded by the photo normalisation (RQ-MED-007).
  static const Set<String> imageExtensions = {
    'jpg',
    'jpeg',
    'png',
    'gif',
    'bmp',
    'webp',
    'tif',
    'tiff',
  };

  /// Image extensions the photo normalisation cannot decode: classified as
  /// photos so that the import rejects them with the RQ-MED-007 message
  /// instead of ignoring them (DEC-MED-016, TASK-NFR-015).
  static const Set<String> undecodableImageExtensions = {'heic', 'heif'};

  /// Extension of the only document type accepted from a share (RQ-MED-013).
  static const String pdfExtension = 'pdf';

  static const String _extensionSeparator = '.';
  static const String _posixSeparator = '/';
  static const String _windowsSeparator = r'\';

  /// Files to attach as photos.
  final List<String> photoPaths;

  /// Files to attach as documents.
  final List<String> documentPaths;

  /// Number of files rejected by the policy.
  final int ignoredCount;

  /// Whether no file is to be attached -- RQ-MED-013 / RQ-MED-014.
  bool get isEmpty => photoPaths.isEmpty && documentPaths.isEmpty;

  /// Photos then documents -- RQ-MED-013 / RQ-MED-014.
  List<String> get allPaths => [...photoPaths, ...documentPaths];

  /// Lower-case extension of the file name of [path], without the dot, or an
  /// empty string; both path separators are honoured -- RQ-MED-014.
  static String _extensionOf(String path) {
    final slash = path.lastIndexOf(_posixSeparator);
    final backslash = path.lastIndexOf(_windowsSeparator);
    final name = path.substring((slash > backslash ? slash : backslash) + 1);
    final dot = name.lastIndexOf(_extensionSeparator);
    return dot <= 0 ? '' : name.substring(dot + 1).toLowerCase();
  }
}
