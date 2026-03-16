/*
* File: post_page.dart
* Description: Defines the PostPage widget and its associated logic.
*
* Notes:
* - This widget represents the page for viewing and filtering posts.
* - It allows users to filter posts by type, province, and fruit.
*
* Author: <Jakphat Jirayoungyeun / Endfield>
* Course: Mobile Application Development Framework
*/

import 'package:flutter/material.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/services.dart';
import 'data/post.dart';

/// Helper: get an emoji for each post type
String typeEmoji(String type) {
  switch (type) {
    case 'ขาย':
      return '💰';
    case 'ซื้อ':
      return '🛒';
    case 'บริจาค':
      return '🎁';
    default:
      return '📌';
  }
}

/// The `PostPage` widget displays a list of posts and allows users to filter them by type, province, and fruit. It also provides a button to create new posts and handles the display of post details, including images and contact information.
/// 
/// Fields:
/// - initialFruit: An optional string that can be used to pre-filter the posts by fruit name.
/// 
/// Usage:
/// - The page loads persisted posts from disk on initialization and applies any provided initial fruit filter.
/// - Users can tap the filter icon in the app bar to open a dialog for filtering posts by type, province, and fruit.
/// - Each post is displayed in a card with its image, fruit name, price, type, province, weight, address, phone number, Line ID, and Facebook. Users can tap the contact information to copy it to the clipboard.
class PostPage extends StatefulWidget {
  final String? initialFruit;
  PostPage({Key? key, this.initialFruit}) : super(key: key);

  @override
  State<PostPage> createState() => _PostPageState();
}

class _PostPageState extends State<PostPage> {
  String? _selectedType;
  String? _selectedProvince;
  String? _selectedFruit;

  /// On initialization, the page checks if an initial fruit filter was provided and applies it.
  /// It also loads any persisted posts from disk to display them in the list.
  @override
  void initState() {
    super.initState();
    if (widget.initialFruit != null) {
      _selectedFruit = widget.initialFruit;
    }
    // load persisted posts (if any)
    loadPostsFromDisk().then((_) {
      if (mounted) setState(() {});
    });
  }

  /// This getter applies the selected filters to the list of posts and returns the filtered list. 
  /// It checks each filter (type, province, fruit) and narrows down the posts accordingly.
  List<Post> get _filteredPosts {
    var filtered = posts;

    if (_selectedType != null) {
      filtered = filtered.where((post) => post.type == _selectedType).toList();
    }

    if (_selectedProvince != null) {
      filtered =
          filtered.where((post) => post.province == _selectedProvince).toList();
    }

    if (_selectedFruit != null) {
      filtered =
          filtered.where((post) => post.fruit == _selectedFruit).toList();
    }

    return filtered;
  }

  /// This method shows a dialog that allows the user to select filters for the posts.
  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) {
        String? tempType = _selectedType;
        String? tempProvince = _selectedProvince;
        String? tempFruit = _selectedFruit;
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('กรองโพสต์'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('ประเภท:', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        FilterChip(
                          label: const Text('ทั้งหมด'),
                          selected: tempType == null,
                          onSelected: (_) => setDialogState(() => tempType = null),
                        ),
                        FilterChip(
                          label: const Text('ขาย'),
                          selected: tempType == 'ขาย',
                          onSelected: (_) => setDialogState(() => tempType = 'ขาย'),
                        ),
                        FilterChip(
                          label: const Text('ซื้อ'),
                          selected: tempType == 'ซื้อ',
                          onSelected: (_) => setDialogState(() => tempType = 'ซื้อ'),
                        ),
                        FilterChip(
                          label: const Text('บริจาค'),
                          selected: tempType == 'บริจาค',
                          onSelected: (_) => setDialogState(() => tempType = 'บริจาค'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text('จังหวัด:', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        FilterChip(
                          label: const Text('ทั้งหมด'),
                          selected: tempProvince == null,
                          onSelected: (_) => setDialogState(() => tempProvince = null),
                        ),
                        ...posts.map((p) => p.province).toSet().map((province) => FilterChip(
                              label: Text(province),
                              selected: tempProvince == province,
                              onSelected: (_) => setDialogState(() => tempProvince = province),
                            )),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text('ผลไม้:', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        FilterChip(
                          label: const Text('ทั้งหมด'),
                          selected: tempFruit == null,
                          onSelected: (_) => setDialogState(() => tempFruit = null),
                        ),
                        ...posts.map((p) => p.fruit).toSet().map((fruit) => FilterChip(
                              label: Text(fruit),
                              selected: tempFruit == fruit,
                              onSelected: (_) => setDialogState(() => tempFruit = fruit),
                            )),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    setState(() {
                      _selectedType = null;
                      _selectedProvince = null;
                      _selectedFruit = null;
                    });
                    Navigator.pop(context);
                  },
                  child: const Text('ล้างตัวกรอง'),
                ),
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('ยกเลิก')),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _selectedType = tempType;
                      _selectedProvince = tempProvince;
                      _selectedFruit = tempFruit;
                    });
                    Navigator.pop(context);
                  },
                  child: const Text('ใช้ตัวกรอง'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  /// Helper: render a post image that may be an asset path OR a user-picked file path
  Widget _buildPostImage({
    required String imgPath,
    double width = 100,
    double height = 100,
    BoxFit fit = BoxFit.cover,
  }) {
    /// Asset images (bundled with the app)
    if (imgPath.startsWith('assets/') || imgPath.startsWith('images/')) {
      return Image.asset(imgPath, width: width, height: height, fit: fit);
    }

    /// User-picked file — read as bytes so Image.memory works on all platforms
    final file = File(imgPath);
    return FutureBuilder<Uint8List>(
      future: file.readAsBytes(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done &&
            snapshot.hasData) {
          return Image.memory(snapshot.data!,
              width: width, height: height, fit: fit);
        }
        if (snapshot.hasError) {
          return Container(
            width: width,
            height: height,
            color: Colors.grey[300],
            child: Icon(Icons.image_not_supported, color: Colors.grey[600]),
          );
        }
        return Container(
          width: width,
          height: height,
          color: Colors.grey[200],
          child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
        );
      },
    );
  }

  /// Return the most recent price for the same fruit from previous posts, or null if not found.
  double? _previousPriceFor(Post post) {
    for (var i = posts.length - 1; i >= 0; i--) {
      final p = posts[i];
      if (identical(p, post)) continue;
      if (p.fruit == post.fruit && p.pricePerKg > 0) return p.pricePerKg;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Post Page'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => CreatePostPage()))
                  .then((_) => setState(() {}));
            },
          ),
        ],
      ),
      body: _filteredPosts.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox, size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text(
                    _selectedType != null || _selectedProvince != null
                        ? 'ไม่พบโพสต์ที่ตรงกับตัวกรอง'
                        : 'ไม่พบโพสต์',
                    style: TextStyle(
                        color: Colors.grey.shade600, fontSize: 16),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _filteredPosts.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final post = _filteredPosts[index];
                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: const [
                      BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4)),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (post.images.isNotEmpty) ...[
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                          child: SizedBox(
                            width: double.infinity,
                            height: 180,
                            child: _buildPostImage(imgPath: post.images.first, width: double.infinity, height: 180, fit: BoxFit.cover),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(child: Text(post.fruit, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
                                    // small metadata: show price or a green "Free" tag when not provided
                                    post.pricePerKg <= 0
                                        ? Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                            decoration: BoxDecoration(color: Colors.green[600], borderRadius: BorderRadius.circular(20)),
                                            child: const Text('Free', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                          )
                                        : Text('${post.pricePerKg.toStringAsFixed(0)} ฿/kg', style: TextStyle(color: Colors.green.shade700, fontWeight: FontWeight.w600)),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  children: [
                                    Chip(label: Text('${typeEmoji(post.type)} ${post.type}')),
                                    Chip(label: Text(post.province)),
                                    Chip(label: Text('${post.weight} kg')),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          // Delete button
                          IconButton(
                            icon: const Icon(Icons.close, size: 20, color: Colors.redAccent),
                            tooltip: 'ลบโพสต์',
                            onPressed: () async {
                              final confirmed = await showDialog<bool>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: const Text('ยืนยันการลบ'),
                                  content: const Text('ต้องการลบโพสต์นี้หรือไม่?'),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('ยกเลิก')),
                                    TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('ลบ', style: TextStyle(color: Colors.red))),
                                  ],
                                ),
                              );
                              if (confirmed == true) {
                                posts.removeAt(index);
                                try {
                                  await savePostsToDisk();
                                } catch (_) {}
                                if (mounted) setState(() {});
                              }
                            },
                          ),
                        ],
                      ),
                      // image already shown at top; no duplicate here
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(child: Text('ที่อยู่: ${post.address}', style: TextStyle(color: Colors.grey.shade700))),
                          const SizedBox(width: 12),
                          Text(post.phoneNumber, style: TextStyle(color: Colors.blue.shade700, fontWeight: FontWeight.w600)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Line ID and Facebook (tap to copy)
                      Row(
                        children: [
                          if (post.lineID.isNotEmpty)
                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  Clipboard.setData(ClipboardData(text: post.lineID));
                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Line ID copied')));
                                },
                                child: Row(
                                  children: [
                                    Icon(Icons.chat_bubble_outline, size: 16, color: Colors.grey.shade700),
                                    const SizedBox(width: 6),
                                    Text('Line: ${post.lineID}', style: TextStyle(color: Colors.grey.shade800)),
                                  ],
                                ),
                              ),
                            ),
                          if (post.facebook.isNotEmpty)
                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  Clipboard.setData(ClipboardData(text: post.facebook));
                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Facebook copied')));
                                },
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Icon(Icons.facebook, size: 16, color: Colors.grey.shade700),
                                    const SizedBox(width: 6),
                                    Text(post.facebook, style: TextStyle(color: Colors.grey.shade800)),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

/// The `CreatePostPage` widget provides a form for users to create a new post. It includes fields for fruit name, type, weight, price, province, address, phone number, Line ID, Facebook, and an image picker. The form validates required fields and saves the new post to disk when submitted.
/// 
/// Fields:
/// - _selectedImageBytes: Stores the bytes of the selected image for preview and saving.
/// - _fruitNameController, _weightController, _pricePerKgController, _provinceController, _addressController, _phoneNumberController, _lineIDController, _facebookController
/// - _fruitNameError, _weightError, _provinceError, _addressError, _phoneError
/// 
/// Usage:
/// - Users can fill out the form and tap the "เสร็จสิ้น" button to create a new post. The form validates required fields and shows error messages if any are missing or invalid. If an image is selected, it is saved to disk and its path is included in the post data.
/// - After successfully creating a post, the page pops back to the previous screen where the new post will be displayed in the list.
/// - The image picker allows users to select an image from their gallery, and the selected image is previewed in the form before submission.
/// - The form includes error handling for required fields and invalid input, ensuring that users provide necessary information before creating a post.
/// - The post data is saved to disk using the existing savePostsToDisk function, allowing it to persist across app restarts.
class CreatePostPage extends StatefulWidget {
  @override
  State<CreatePostPage> createState() => _CreatePostPageState();
}

class _CreatePostPageState extends State<CreatePostPage> {
  /// Store bytes instead of File so Image.memory works on Android
  Uint8List? _selectedImageBytes;
  final ImagePicker _imagePicker = ImagePicker();

  late TextEditingController _fruitNameController;
  String? _selectedType;
  late TextEditingController _weightController;
  late TextEditingController _pricePerKgController;
  late TextEditingController _provinceController;
  late TextEditingController _addressController;
  late TextEditingController _phoneNumberController;
  late TextEditingController _lineIDController;
  late TextEditingController _facebookController;

  /// validation flags for required fields
  bool _fruitNameError = false;
  bool _weightError = false;
  bool _provinceError = false;
  bool _addressError = false;
  bool _phoneError = false;

  /// On initialization, the page sets up the text controllers for the form fields and initializes the selected type to 'ซื้อ' (buy).
  @override
  void initState() {
    super.initState();
    _fruitNameController = TextEditingController();
    _selectedType = 'ซื้อ';
    _weightController = TextEditingController();
    _pricePerKgController = TextEditingController();
    _provinceController = TextEditingController();
    _addressController = TextEditingController();
    _phoneNumberController = TextEditingController();
    _lineIDController = TextEditingController();
    _facebookController = TextEditingController();
  }

  /// On disposal, the page disposes of all the text controllers to free up resources.
  @override
  void dispose() {
    _fruitNameController.dispose();
    _weightController.dispose();
    _pricePerKgController.dispose();
    _provinceController.dispose();
    _addressController.dispose();
    _phoneNumberController.dispose();
    _lineIDController.dispose();
    _facebookController.dispose();
    super.dispose();
  }

  /// This method allows the user to pick an image from their gallery.
  /// It uses the ImagePicker package to select an image and reads its bytes to store in the _selectedImageBytes variable for preview and later saving.
  Future<void> _pickImage() async {
    final XFile? pickedFile =
        await _imagePicker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      /// Read bytes immediately — works on Android, iOS, and web
      final bytes = await pickedFile.readAsBytes();
      setState(() => _selectedImageBytes = bytes);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Post Page')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Center(
            child: SizedBox(
              width: 400,
              child: Column(
                children: [
                  TextField(
                    controller: _fruitNameController,
                    decoration: InputDecoration(
                        border: const OutlineInputBorder(),
                        labelText: 'ชื่อผลไม้ *',
                        errorText: _fruitNameError ? 'จำเป็นต้องกรอก' : null),
                  ),
                  const SizedBox(height: 12),
                  DropdownButton<String>(
                    value: _selectedType,
                    isExpanded: true,
                    items: ['ซื้อ', 'ขาย', 'บริจาค']
                        .map((t) =>
                            DropdownMenuItem(value: t, child: Text(t)))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedType = v),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _weightController,
                    decoration: InputDecoration(
                        border: const OutlineInputBorder(),
                        labelText: 'น้ำหนัก (kg) *',
                        errorText: _weightError ? 'ระบุเป็นตัวเลขที่มากกว่า 0' : null),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _pricePerKgController,
                    decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'ราคา (บาท/kg)'),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _provinceController,
                    decoration: InputDecoration(
                        border: const OutlineInputBorder(),
                        labelText: 'จังหวัด *',
                        errorText: _provinceError ? 'จำเป็นต้องกรอก' : null),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _addressController,
                    decoration: InputDecoration(
                        border: const OutlineInputBorder(),
                        labelText: 'ที่อยู่ *',
                        errorText: _addressError ? 'จำเป็นต้องกรอก' : null),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _phoneNumberController,
                    decoration: InputDecoration(
                        border: const OutlineInputBorder(),
                        labelText: 'เบอร์โทรศัพท์ *',
                        errorText: _phoneError ? 'จำเป็นต้องกรอก' : null),
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _lineIDController,
                    decoration: const InputDecoration(
                        border: OutlineInputBorder(), labelText: 'Line ID'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _facebookController,
                    decoration: const InputDecoration(
                        border: OutlineInputBorder(), labelText: 'Facebook'),
                  ),
                  const SizedBox(height: 16),

                  // Image picker preview — uses Image.memory for Android safety
                  GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      width: double.infinity,
                      height: 180,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.grey[100],
                      ),
                      child: _selectedImageBytes != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: SizedBox(
                                width: double.infinity,
                                height: 140,
                                child: Image.memory(
                                  _selectedImageBytes!,
                                  width: double.infinity,
                                  height: 140,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            )
                          : const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_photo_alternate,
                                    size: 48, color: Colors.grey),
                                SizedBox(height: 8),
                                Text('แตะเพื่อเลือกรูปภาพ',
                                    style: TextStyle(color: Colors.grey)),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('ยกเลิก'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () async {
                          // validate required fields
                          final fruitEmpty = _fruitNameController.text.trim().isEmpty;
                          final provinceEmpty = _provinceController.text.trim().isEmpty;
                          final addressEmpty = _addressController.text.trim().isEmpty;
                          final phoneEmpty = _phoneNumberController.text.trim().isEmpty;
                          final weightVal = double.tryParse(_weightController.text);
                          final weightInvalid = weightVal == null || weightVal <= 0;

                          setState(() {
                            _fruitNameError = fruitEmpty;
                            _provinceError = provinceEmpty;
                            _addressError = addressEmpty;
                            _phoneError = phoneEmpty;
                            _weightError = weightInvalid;
                          });

                          if (fruitEmpty || provinceEmpty || addressEmpty || phoneEmpty || weightInvalid) {
                            return;
                          }

                          final images = <String>[];
                          if (_selectedImageBytes != null) {
                            try {
                              final dir = await getApplicationDocumentsDirectory();
                              final filename = 'post_image_${DateTime.now().millisecondsSinceEpoch}.jpg';
                              final file = File('${dir.path}/$filename');
                              await file.writeAsBytes(_selectedImageBytes!);
                              images.add(file.path);
                            } catch (e) {
                              // ignore file save errors, continue without image
                            }
                          }

                          final newPost = Post(
                            type: _selectedType ?? 'ซื้อ',
                            fruit: _fruitNameController.text.trim(),
                            weight: weightVal ?? 0.0,
                            pricePerKg: double.tryParse(_pricePerKgController.text) ?? 0.0,
                            province: _provinceController.text.trim(),
                            address: _addressController.text.trim(),
                            phoneNumber: _phoneNumberController.text.trim(),
                            lineID: _lineIDController.text.trim(),
                            facebook: _facebookController.text.trim(),
                            images: images,
                          );

                          posts.insert(0, newPost);
                          try {
                            await savePostsToDisk();
                          } catch (_) {}
                          Navigator.pop(context);
                        },
                        child: const Text('เสร็จสิ้น'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}