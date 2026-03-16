/*
* File: filter_page.dart
* Description: Defines the FilterPage widget and its associated logic.
*
* Notes:
* - The FilterPage widget allows users to pick an image and apply various filters to it.
* - It uses the image_picker and image packages to handle image selection and processing.
*
* Author: <Jakphat Jirayoungyeun / Endfield>
* Course: Mobile Application Development Framework
*/

import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;

/// The `FilterPage` widget allows users to select an image and apply various filters to it.
/// 
/// Fields:
/// - _selectedImage: The currently selected image file.
/// - _filteredBytes: The bytes of the currently filtered image (if any).
/// - _imagePicker: An instance of `ImagePicker` to handle image selection.
/// - _currentFilter: A string representing the name of the currently applied filter.
/// 
/// Usage:
/// - Users can tap on the image area to select an image from their gallery.
class FilterPage extends StatefulWidget {
  @override
  State<FilterPage> createState() => _FilterPageState();
}

class _FilterPageState extends State<FilterPage> {
  File? _selectedImage;
  Uint8List? _filteredBytes;
  final ImagePicker _imagePicker = ImagePicker();
  String _currentFilter = 'None';

  /// Fetches an image from the user's gallery and updates the state with the selected image.
  /// 
  /// This method uses the `image_picker` package to allow the user to select an image. 
  /// If an image is selected, it updates the `_selectedImage` field and resets the `_filteredBytes` and `_currentFilter` to their default states.
  Future<void> _pickImage() async {
    final XFile? pickedFile = await _imagePicker.pickImage(
      source: ImageSource.gallery,
    );
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
        _filteredBytes = null;  // ← changed
        _currentFilter = 'None';
      });
    }
  }

  /// Fetches the bytes of the selected image, applies the specified filter, and updates the state with the filtered image bytes.
  /// 
  /// This method first checks if an image has been selected. If so, it reads the image bytes and decodes it using the `image` package.
  /// Depending on the `filterName` provided, it applies the corresponding filter to the image.
  /// The resulting filtered image is then encoded back to PNG format and stored in `_filteredBytes`, which is used to display the filtered image in the UI.
  Future<void> _applyFilter(String filterName) async {
    if (_selectedImage == null) return;

    try {
      final imageBytes = await _selectedImage!.readAsBytes();
      img.Image? image = img.decodeImage(imageBytes);

      if (image == null) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('ไม่สามารถอ่านไฟล์รูปภาพ')));
        return;
      }

      img.Image filtered;

      switch (filterName) {
        case 'grayscale':
          filtered = _applyGrayscale(image);
          break;
        case 'contrast':
          filtered = _applyContrast(image);
          break;
        case 'gauss blur':
          filtered = _applyGaussianBlur(image);
          break;
        case 'sobel':
          filtered = _applySobel(image);
          break;
        default:
          filtered = image;
      }

      final png = Uint8List.fromList(img.encodePng(filtered));

      if (!mounted) return;
      setState(() {
        _filteredBytes = png;
        _currentFilter = filterName;
      });
    } catch (e, st) {
      print('Error applying filter: $e\n$st');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('เกิดข้อผิดพลาดขณะประมวลผลรูปภาพ')));
      }
    }
  }

  /// Applies a grayscale filter to the given image.
  img.Image _applyGrayscale(img.Image image) {
  final gray = img.grayscale(image);
  /// Convert luminance to RGBA by copying into a new RGBA image
  final rgba = img.Image(width: gray.width, height: gray.height);
  for (int y = 0; y < gray.height; y++) {
    for (int x = 0; x < gray.width; x++) {
      final pixel = gray.getPixel(x, y);
      final l = pixel.r.toInt();
      rgba.setPixelRgba(x, y, l, l, l, 255);
    }
  }
  return rgba;
}

  /// Applies a contrast filter to the given image.
  img.Image _applyContrast(img.Image image) {
    return img.adjustColor(image, contrast: 2.0);
  }

  /// Applies a gauss blur filter to the given image.
  img.Image _applyGaussianBlur(img.Image image) {
    return img.gaussianBlur(image, radius: 5);
  }
  
  /// Applies a sobel edge detection filter to the given image.
  img.Image _applySobel(img.Image image) {
  final edge = img.sobel(image);
  final rgba = img.Image(width: edge.width, height: edge.height);
  for (int y = 0; y < edge.height; y++) {
    for (int x = 0; x < edge.width; x++) {
      final pixel = edge.getPixel(x, y);
      final l = pixel.r.toInt();
      rgba.setPixelRgba(x, y, l, l, l, 255);
    }
  }
  return rgba;
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Filter Page')),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: _pickImage,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: _filteredBytes != null
                          ? Column(
                              children: [
                                // ← FIX: Image.memory works on all platforms
                                LayoutBuilder(builder: (context, constraints) {
                                  final maxHeight = MediaQuery.of(context).size.height * 0.45;
                                  final size = math.min(constraints.maxWidth * 0.8, maxHeight);
                                  return Image.memory(
                                    _filteredBytes!,
                                    height: size,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                  );
                                }),
                                const SizedBox(height: 8),
                                Text('Filter: $_currentFilter'),
                              ],
                            )
                          : _selectedImage != null
                              ? Column(
                                  children: [
                                    LayoutBuilder(builder: (context, constraints) {
                                      final maxHeight = MediaQuery.of(context).size.height * 0.45;
                                      final size = math.min(constraints.maxWidth * 0.8, maxHeight);
                                      return Image.file(
                                        _selectedImage!,
                                        height: size,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                      );
                                    }),
                                    const SizedBox(height: 8),
                                    const Text('Tap to change photo'),
                                  ],
                                )
                              : const Column(
                                  children: [
                                    Icon(Icons.image, size: 48, color: Colors.grey),
                                    SizedBox(height: 8),
                                    Text('Tap to upload photo'),
                                  ],
                                ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const Text('Apply filters to your photo'),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _applyFilter('grayscale'),
                  icon: const Icon(Icons.filter),
                  label: const Text('Grayscale'),
                ),
                ElevatedButton.icon(
                  onPressed: () => _applyFilter('contrast'),
                  icon: const Icon(Icons.brightness_7),
                  label: const Text('Contrast'),
                ),
                ElevatedButton.icon(
                  onPressed: () => _applyFilter('gauss blur'),
                  icon: const Icon(Icons.blur_on),
                  label: const Text('Blur'),
                ),
                ElevatedButton.icon(
                  onPressed: () => _applyFilter('sobel'),
                  icon: const Icon(Icons.highlight),
                  label: const Text('Edge'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}