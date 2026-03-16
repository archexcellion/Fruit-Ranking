/*
* File: main.dart
* Description: Main entry point for the Flutter application.
*
* Notes:
* - This file contains the main function and the MyApp widget.
* - The MyApp widget sets up the MaterialApp with a basic theme and home page.
*
* Author: <Jakphat Jirayoungyeun / Endfield>
* Course: Mobile Application Development Framework
*/

import 'package:flutter/material.dart';
import 'home_page.dart';

/// The main function is the entry point of the Flutter application.
/// 
/// It calls the runApp function with an instance of MyApp, which sets up the MaterialApp and the home page.
void main() {
  runApp(MyApp());
}

/// The `MyApp` class is a stateless widget that represents the root of the application.
/// 
/// Fields:
/// - None
/// 
/// Usage:
/// - This widget is used as the root of the application and is passed to the runApp
/// function to start the Flutter app.
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My App',
      home: MyHomePage(),
      theme: ThemeData(primarySwatch: Colors.green),
    );
  }
}
