/*
 * File: storage_io.dart
 * Description: IO-specific implementation for saving and loading data to disk.
 *
 * Notes:
 * - This file contains the mobile/desktop (non-web) logic for saving and loading
 *   simple string values to files under the application documents directory.
 *
 * Author: <Jakphat Jirayoungyeun / Endfield>
 */

import 'dart:async';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

/// Save a string value under a simple filename in the application documents directory.
///
/// The `key` is used as the filename. The function writes `value` to the file
/// and completes when the write finishes. On platforms where the documents
/// directory is not available the call will throw.
Future<void> saveString(String key, String value) async {
  final dir = await getApplicationDocumentsDirectory();
  final file = File('${dir.path}/$key');
  await file.writeAsString(value);
}

/// Load a previously saved string value by filename (`key`).
///
/// Returns the file contents as a string, or `null` if the file does not exist.
/// May throw if the platform does not provide a documents directory or if
/// reading the file fails.
Future<String?> loadString(String key) async {
  final dir = await getApplicationDocumentsDirectory();
  final file = File('${dir.path}/$key');
  if (!await file.exists()) return null;
  return await file.readAsString();
}
