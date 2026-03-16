/*
* File: post.dart
* Description: Defines the Post class and a list of sample posts.
*
* Notes:
* - The Post class has properties for type, fruit, weight, price per kg, and location information.
* - The posts list contains sample data for three posts: one for selling apples, one for buying bananas, and one for selling cherries.
* - Each post has a list of image URLs that can be used for visualization.
*
* Author: <Jakphat Jirayoungyeun / Endfield>
* Course: Mobile Application Development Framework
*/

import 'dart:convert';
import '../storage.dart';

/// The `Post` class represents a post for buying or selling fruits with associated properties.
/// 
/// Fields:
/// - type: The type of the post ('ขาย' or 'ซื้อ').
/// - fruit: The name of the fruit (e.g., "Apple").
/// - weight: The weight of the fruit in kilograms.
/// - pricePerKg: The price per kilogram of the fruit in Thai Baht.
/// - province: The province where the fruit is available.
/// - address: The address where the fruit is available.
/// - phoneNumber: The phone number of the seller/buyer.
/// - lineID: The Line ID of the seller/buyer.
/// - facebook: The Facebook profile of the seller/buyer.
/// - images: A list of image URLs for the fruit.
/// 
/// Usage:
/// - Create an instance of `Post` by providing the required fields.
/// - Access the properties of the post instance to retrieve information about the post.
/// - Use the `toJson` method to convert a post instance to a JSON map for storage or transmission.
class Post {
  final String type;
  final String fruit; 
  final double weight;
  final double pricePerKg;
  final String province;
  final String address;
  final String phoneNumber;
  final String lineID;
  final String facebook;
  final List<String> images;

  Post({
    required this.type,
    required this.fruit,
    required this.weight,
    this.pricePerKg = 0.0,
    required this.province,
    required this.address,
    required this.phoneNumber,
    this.lineID = '',
    this.facebook = '',
    this.images = const [],
  });

  /// Factory constructor to create a Post instance from a JSON map
  factory Post.fromJson(Map<String, dynamic> json) => Post(
        type: json['type'] as String? ?? '',
        fruit: json['fruit'] as String? ?? '',
        weight: (json['weight'] as num?)?.toDouble() ?? 0.0,
        pricePerKg: (json['pricePerKg'] as num?)?.toDouble() ?? 0.0,
        province: json['province'] as String? ?? '',
        address: json['address'] as String? ?? '',
        phoneNumber: json['phoneNumber'] as String? ?? '',
        lineID: json['lineID'] as String? ?? '',
        facebook: json['facebook'] as String? ?? '',
        images: ((json['images'] as List<dynamic>?)?.cast<String>() ?? [])
            .map((s) => s.startsWith('images/') ? 'assets/$s' : s)
            .toList(),
      );
  /// Method to convert a Post instance to a JSON map
  Map<String, dynamic> toJson() => {
        'type': type,
        'fruit': fruit,
        'weight': weight,
        'pricePerKg': pricePerKg,
        'province': province,
        'address': address,
        'phoneNumber': phoneNumber,
        'lineID': lineID,
        'facebook': facebook,
        'images': images,
      };
}

/// Sample data for posts
final List<Post> posts = [
  Post(
    type: 'ขาย',
    fruit: 'Apple',
    weight: 10.0,
    pricePerKg: 5,
    province: 'เชียงใหม่',
    address: '123 Apple St.',
    phoneNumber: '123-456-7890',
    lineID: 'line123',
    facebook: 'fb.com/apple',
    images: ['assets/images/apple.png'],
  ),
  Post(
    type: 'ซื้อ',
    fruit: 'Banana',
    weight: 20.0,
    pricePerKg: 2,
    province: 'กรุงเทพฯ',
    address: '456 Banana Ave.',
    phoneNumber: '987-654-3210',
    lineID: 'line456',
    facebook: 'fb.com/banana',
    images: ['assets/images/banana.png'],
  ),
  Post(
    type: 'ขาย',
    fruit: 'Cherry',
    weight: 5.0,
    pricePerKg: 10,
    province: 'ภูเก็ต',
    address: '789 Cherry Blvd.',
    phoneNumber: '555-555-5555',
    lineID: 'line789',
    facebook: 'fb.com/cherry',
    images: ['assets/images/cherry.png'],
  ),
];

/// Persistence helpers using conditional storage (web localStorage or IO files)
///
/// Save the current list of posts to disk as a JSON file
/// This function converts the list of posts to a JSON string and saves it to disk using the saveString function from storage.dart.
Future<void> savePostsToDisk() async {
  try {
    /// Convert the list of posts to a JSON string
    final jsonStr = jsonEncode(posts.map((p) => p.toJson()).toList());
    await saveString('posts.json', jsonStr);
    try {
      /// ignore: avoid_print
      print('Saved posts to storage');
    } catch (_) {}
  } catch (_) {}
}

/// Load posts from disk and update the in-memory list
///
/// If the file exists, it loads the posts into memory. If the file doesn't exist, it seeds the file with current defaults.
/// If the file doesn't exist, it seeds the file with current defaults.
Future<void> loadPostsFromDisk() async {
  try {
    final contents = await loadString('posts.json');
    if (contents == null) {
      /// seed file with current defaults
      await savePostsToDisk();
      return;
    }
    try {
      /// ignore: avoid_print
      print('Loaded posts contents: $contents');
    } catch (_) {}
    final data = jsonDecode(contents) as List<dynamic>;
    posts.clear();
    posts.addAll(data.map((e) => Post.fromJson(e as Map<String, dynamic>)));
  } catch (_) {}
}