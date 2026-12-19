// RQ-MED-013 / RQ-MED-014 / DEC-MED-013 / DEC-MED-017
// Riverpod providers binding the external file intake by platform.
// Generated with Claude Code

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/services/shared_file_source.dart';
import '../sharing/no_shared_file_source.dart';
import '../sharing/receive_sharing_file_source.dart';

part 'external_file_providers.g.dart';

/// Shared file source: the share intent plugin on Android, none elsewhere;
/// tests override it -- RQ-MED-013 / DEC-MED-013.
@Riverpod(keepAlive: true)
SharedFileSource sharedFileSource(Ref ref) => Platform.isAndroid
    ? ReceiveSharingFileSource()
    : const NoSharedFileSource();

/// Whether files can be dropped onto the item form (Windows only); tests
/// override it -- RQ-MED-014 / DEC-MED-017.
@Riverpod(keepAlive: true)
bool fileDropSupported(Ref ref) => Platform.isWindows;
