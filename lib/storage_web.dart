/*
* File: storage_web.dart
* Description: Web-specific implementation for saving and loading data.
*
* Notes:
* - This file contains the web-specific logic for saving and loading data to/from browser localStorage.
*
* Author: <Jakphat Jirayoungyeun / Endfield>
* Course: Mobile Application Development Framework
*/

import 'dart:async';
import 'dart:html' as html;

/// Saves a string value to browser localStorage with the given key.
///
/// Returns a Future that completes when the value is saved.
/// Throws an exception if saving fails.
Future<void> saveString(String key, String value) async {
  html.window.localStorage[key] = value;
}

/// Loads a string value from browser localStorage with the given key.
///
/// Returns a Future that completes with the loaded value, or null if the key does not exist.
/// Throws an exception if loading fails.
Future<String?> loadString(String key) async {
  return html.window.localStorage[key];
}
