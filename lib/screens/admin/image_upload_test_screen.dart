import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/image_upload_service.dart';

class ImageUploadTestScreen extends StatefulWidget {
  const ImageUploadTestScreen({super.key});

  @override
  State<ImageUploadTestScreen> createState() => _ImageUploadTestScreenState();
}

class _ImageUploadTestScreenState extends State<ImageUploadTestScreen> {
  final ImagePicker _picker = ImagePicker();
  File? _selectedImage;
  bool _isUploading = false;
  String? _uploadedImageUrl;
  String _uploadMessage = '';

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
          _uploadedImageUrl = null;
          _uploadMessage = '';
        });
      }
    } catch (e) {
      setState(() {
        _uploadMessage = 'Error picking image: $e';
      });
    }
  }

  Future<void> _uploadFestivalImage() async {
    if (_selectedImage == null) return;

    setState(() {
      _isUploading = true;
      _uploadMessage = '';
    });

    try {
      final response = await ImageUploadService.uploadFestivalImage(_selectedImage!);
      
      if (response.isSuccess && response.data != null) {
        setState(() {
          _uploadedImageUrl = response.data!['url'];
          _uploadMessage = 'Festival image uploaded successfully!';
        });
      } else {
        setState(() {
          _uploadMessage = 'Upload failed: ${response.error}';
        });
      }
    } catch (e) {
      setState(() {
        _uploadMessage = 'Upload error: $e';
      });
    } finally {
      setState(() {
        _isUploading = false;
      });
    }
  }

  Future<void> _uploadArtistImage() async {
    if (_selectedImage == null) return;

    setState(() {
      _isUploading = true;
      _uploadMessage = '';
    });

    try {
      final response = await ImageUploadService.uploadArtistImage(_selectedImage!);
      
      if (response.isSuccess && response.data != null) {
        setState(() {
          _uploadedImageUrl = response.data!['url'];
          _uploadMessage = 'Artist image uploaded successfully!';
        });
      } else {
        setState(() {
          _uploadMessage = 'Upload failed: ${response.error}';
        });
      }
    } catch (e) {
      setState(() {
        _uploadMessage = 'Upload error: $e';
      });
    } finally {
      setState(() {
        _isUploading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Image Upload Test'),
        backgroundColor: theme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Pick Image Button
            ElevatedButton.icon(
              onPressed: _pickImage,
              icon: const Icon(Icons.image),
              label: const Text('Pick Image from Gallery'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),

            const SizedBox(height: 16),

            // Selected Image Preview
            if (_selectedImage != null) ...[
              Container(
                height: 200,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    _selectedImage!,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Upload Buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isUploading ? null : _uploadFestivalImage,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                      ),
                      child: _isUploading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Text('Upload as Festival'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isUploading ? null : _uploadArtistImage,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                      child: _isUploading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Text('Upload as Artist'),
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 16),

            // Upload Message
            if (_uploadMessage.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _uploadMessage.contains('successfully') 
                      ? Colors.green[50] 
                      : Colors.red[50],
                  border: Border.all(
                    color: _uploadMessage.contains('successfully') 
                        ? Colors.green 
                        : Colors.red,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _uploadMessage,
                  style: TextStyle(
                    color: _uploadMessage.contains('successfully') 
                        ? Colors.green[800] 
                        : Colors.red[800],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Uploaded Image Preview
            if (_uploadedImageUrl != null) ...[
              const Text(
                'Uploaded Image:',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                height: 200,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    _uploadedImageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey[200],
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.error, size: 48, color: Colors.grey[400]),
                            const SizedBox(height: 8),
                            Text(
                              'Failed to load uploaded image',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'URL: $_uploadedImageUrl',
                              style: TextStyle(
                                color: Colors.grey[500],
                                fontSize: 10,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
