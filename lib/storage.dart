/*
* File: storage.dart
* Description: Defines storage functions for saving and loading data.
*
* Notes:
* - This file contains the logic for saving and loading data to/from disk.
* - It uses conditional exports to use different storage mechanisms on web and IO platforms.
*
* Author: <Jakphat Jirayoungyeun / Endfield>
* Course: Mobile Application Development Framework
*/

// Conditional export: uses browser localStorage on web, file storage on IO.
export 'storage_io.dart' if (dart.library.html) 'storage_web.dart';
