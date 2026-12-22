// RQ-MED-001 / RQ-MED-002 / RQ-MED-003 / RQ-MED-008 / DEC-MED-002 / DEC-MED-012
// Abstraction over image_picker and file_picker for testable media selection.
// Interface + concrete implementation + Riverpod provider.
// Generated with Claude Code (v2.0 changes)

import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'media_picker_service.g.dart';

// ---------------------------------------------------------------------------
// Value object
// ---------------------------------------------------------------------------

/// Represents a file selected by the user via camera or file picker.
/// RQ-MED-001 / RQ-MED-002 / RQ-MED-003 / RQ-MED-008
class PickedFile {
  const PickedFile({required this.fileName, required this.filePath});

  final String fileName;
  final String filePath;
}

// ---------------------------------------------------------------------------
// Interface -- DEC-MED-002
// ---------------------------------------------------------------------------

/// Abstraction over platform image/file pickers -- DEC-MED-002.
///
/// Enables unit testing of form logic without invoking real platform dialogs.
/// RQ-MED-001 / RQ-MED-002 / RQ-MED-003 / RQ-MED-008
abstract interface class MediaPickerService {
  /// Whether the device has a camera available -- RQ-MED-002.
  Future<bool> isCameraAvailable();

  /// Pick a photo from the device camera -- RQ-MED-001.
  Future<PickedFile?> pickPhotoFromCamera();

  /// Pick a photo from the file system (gallery) -- RQ-MED-001.
  Future<PickedFile?> pickPhotoFromGallery();

  /// Pick several photos at once from the file system -- RQ-MED-008.
  Future<List<PickedFile>> pickPhotosFromGallery();

  /// Pick one or several document files from the file system -- RQ-MED-003.
  Future<List<PickedFile>> pickDocuments();
}

// ---------------------------------------------------------------------------
// Implementation
// ---------------------------------------------------------------------------

/// Concrete [MediaPickerService] delegating to `image_picker` and
/// `file_picker` -- DEC-MED-002.
/// RQ-MED-001 / RQ-MED-002 / RQ-MED-003 / RQ-MED-008
class MediaPickerServiceImpl implements MediaPickerService {
  MediaPickerServiceImpl({ImagePicker? imagePicker})
    : _imagePicker = imagePicker ?? ImagePicker();

  final ImagePicker _imagePicker;

  /// Longest side of a picked photo, in pixels (DEC-MED-012).
  static const double maxPhotoSide = 2560;

  /// JPEG quality of a picked photo, 0-100 (DEC-MED-012).
  static const int photoQuality = 85;

  // RQ-MED-001 / RQ-MED-002 / RQ-MED-003 / RQ-MED-008
  @override
  Future<bool> isCameraAvailable() async {
    return _imagePicker.supportsImageSource(ImageSource.camera);
  }

  // RQ-MED-001 / RQ-MED-002 / RQ-MED-003 / RQ-MED-008
  @override
  Future<PickedFile?> pickPhotoFromCamera() async {
    final XFile? xfile = await _imagePicker.pickImage(
      source: ImageSource.camera,
      maxWidth: maxPhotoSide,
      maxHeight: maxPhotoSide,
      imageQuality: photoQuality,
    );
    if (xfile == null) return null;
    return PickedFile(fileName: xfile.name, filePath: xfile.path);
  }

  // RQ-MED-001 / RQ-MED-002 / RQ-MED-003 / RQ-MED-008
  @override
  Future<PickedFile?> pickPhotoFromGallery() async {
    final XFile? xfile = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: maxPhotoSide,
      maxHeight: maxPhotoSide,
      imageQuality: photoQuality,
    );
    if (xfile == null) return null;
    return PickedFile(fileName: xfile.name, filePath: xfile.path);
  }

  // RQ-MED-001 / RQ-MED-002 / RQ-MED-003 / RQ-MED-008
  @override
  Future<List<PickedFile>> pickPhotosFromGallery() async {
    final List<XFile> xfiles = await _imagePicker.pickMultiImage(
      maxWidth: maxPhotoSide,
      maxHeight: maxPhotoSide,
      imageQuality: photoQuality,
    );
    return [
      for (final x in xfiles) PickedFile(fileName: x.name, filePath: x.path),
    ];
  }

  // RQ-MED-001 / RQ-MED-002 / RQ-MED-003 / RQ-MED-008
  @override
  Future<List<PickedFile>> pickDocuments() async {
    final FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
    );
    if (result == null) return const [];
    return [
      for (final file in result.files)
        if (file.path != null)
          PickedFile(fileName: file.name, filePath: file.path!),
    ];
  }
}

// ---------------------------------------------------------------------------
// Provider
// ---------------------------------------------------------------------------

/// Provides the [MediaPickerService] singleton -- DEC-MED-002.
/// RQ-MED-001 / RQ-MED-002 / RQ-MED-003 / RQ-MED-008
@Riverpod(keepAlive: true)
MediaPickerService mediaPickerService(MediaPickerServiceRef ref) {
  return MediaPickerServiceImpl();
}
