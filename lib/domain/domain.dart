// RQ-NFR-001 / DEC-NFR-009 / RQ-DAT-001 / RQ-OBJ-004 / RQ-OBJ-021
// Domain layer barrel export.
//
// IMPORTANT: This file must NEVER import from lib/presentation/ or lib/data/.

export 'dossier/dossier.dart';
export 'entities/app_settings.dart';
export 'entities/item.dart';
export 'entities/item_condition.dart';
export 'entities/media_attachment.dart';
export 'entities/tag.dart';
export 'repositories/item_repository.dart';
export 'repositories/media_repository.dart';
export 'repositories/settings_repository.dart';
export 'repositories/tag_repository.dart';
export 'services/media_store.dart';
export 'services/pdf_export_service.dart';
export 'services/save_location_service.dart';
export 'services/share_service.dart';
export 'services/zip_export_service.dart';
export 'usecases/delete_items_use_case.dart';
export 'validation/item_completeness.dart';
export 'validation/item_validation.dart';
export 'validation/tag_validation.dart';
export 'value_objects/money.dart';
export 'value_objects/sort_option.dart';
