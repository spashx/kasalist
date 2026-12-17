// RQ-MED-001 / RQ-MED-003 / RQ-MED-008
// Configurable MediaPickerService fake shared by item form tests.
// Generated with Claude Code

import 'package:flutins/presentation/item_form/services/media_picker_service.dart';

/// Returns the configured results instead of opening platform pickers.
/// RQ-MED-001 / RQ-MED-003 / RQ-MED-008
class FakeMediaPickerService implements MediaPickerService {
  bool cameraAvailable = false;
  PickedFile? cameraResult;
  PickedFile? galleryResult;
  List<PickedFile> galleryMultiResult = [];
  List<PickedFile> documentsResult = [];

  // RQ-MED-001 / RQ-MED-003 / RQ-MED-008
  @override
  Future<bool> isCameraAvailable() async => cameraAvailable;

  // RQ-MED-001 / RQ-MED-003 / RQ-MED-008
  @override
  Future<PickedFile?> pickPhotoFromCamera() async => cameraResult;

  // RQ-MED-001 / RQ-MED-003 / RQ-MED-008
  @override
  Future<PickedFile?> pickPhotoFromGallery() async => galleryResult;

  // RQ-MED-001 / RQ-MED-003 / RQ-MED-008
  @override
  Future<List<PickedFile>> pickPhotosFromGallery() async => galleryMultiResult;

  // RQ-MED-001 / RQ-MED-003 / RQ-MED-008
  @override
  Future<List<PickedFile>> pickDocuments() async => documentsResult;
}
