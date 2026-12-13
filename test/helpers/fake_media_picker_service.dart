// RQ-MED-001 / RQ-MED-003 / RQ-MED-008
// Configurable MediaPickerService fake shared by item form tests.
// Generated with Claude Code

import 'package:flutins/presentation/item_form/services/media_picker_service.dart';

/// Returns the configured results instead of opening platform pickers.
class FakeMediaPickerService implements MediaPickerService {
  bool cameraAvailable = false;
  PickedFile? cameraResult;
  PickedFile? galleryResult;
  List<PickedFile> galleryMultiResult = [];
  List<PickedFile> documentsResult = [];

  @override
  Future<bool> isCameraAvailable() async => cameraAvailable;

  @override
  Future<PickedFile?> pickPhotoFromCamera() async => cameraResult;

  @override
  Future<PickedFile?> pickPhotoFromGallery() async => galleryResult;

  @override
  Future<List<PickedFile>> pickPhotosFromGallery() async => galleryMultiResult;

  @override
  Future<List<PickedFile>> pickDocuments() async => documentsResult;
}
