import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../utils/app_config.dart';

class NetworkImageWidget extends StatelessWidget {
  final String imageUrl;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Widget? placeholder;
  final Widget? errorWidget;

  const NetworkImageWidget({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.placeholder,
    this.errorWidget,
  });

  String get _processedImageUrl {
    // If the URL is already a complete URL (starts with http/https), use it as is
    if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://')) {
      return imageUrl;
    }
    
    // If it's a relative path (starts with /storage/), prepend the API base URL
    if (imageUrl.startsWith('/storage/')) {
      return AppConfig.apiBaseUrl.replaceAll('/api', '') + imageUrl;
    }
    
    // For any other case, treat it as a relative path
    return AppConfig.apiBaseUrl.replaceAll('/api', '') + '/' + imageUrl;
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      // For web, we need to handle CORS issues differently
      return _buildWebImage();
    } else {
      // For mobile platforms, use regular Image.network
      return _buildMobileImage();
    }
  }

  Widget _buildWebImage() {
    // For web, try to load the image with proper headers
    // If it fails, show a fallback explaining the CORS issue
    return Image.network(
      _processedImageUrl,
      fit: fit,
      width: width,
      height: height,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return placeholder ??
            Container(
              width: width,
              height: height,
              color: Colors.grey[200],
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        value: loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded /
                                loadingProgress.expectedTotalBytes!
                            : null,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Loading image...',
                      style: TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            );
      },
      errorBuilder: (context, error, stackTrace) {
        debugPrint('Image loading error: $error');
        debugPrint('Failed URL: $_processedImageUrl');
        
        // Create a more informative error widget for web
        return errorWidget ??
            Container(
              width: width,
              height: height,
              color: Colors.grey[100],
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.public_off,
                    size: 48,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'External Image',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Blocked by browser security',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: Colors.blue[200]!),
                    ),
                    child: const Text(
                      'Works on mobile app',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.blue,
                      ),
                    ),
                  ),
                ],
              ),
            );
      },
    );
  }

  Widget _buildMobileImage() {
    return Image.network(
      _processedImageUrl,
      fit: fit,
      width: width,
      height: height,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return placeholder ??
            Container(
              width: width,
              height: height,
              color: Colors.grey[200],
              child: Center(
                child: CircularProgressIndicator(
                  value: loadingProgress.expectedTotalBytes != null
                      ? loadingProgress.cumulativeBytesLoaded /
                          loadingProgress.expectedTotalBytes!
                      : null,
                ),
              ),
            );
      },
      errorBuilder: (context, error, stackTrace) {
        debugPrint('Image loading error: $error');
        return errorWidget ??
            Container(
              width: width,
              height: height,
              color: Colors.grey[300],
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.image_not_supported, size: 48),
                  SizedBox(height: 8),
                  Text(
                    'Image not available',
                    style: TextStyle(fontSize: 12),
                  ),
                ],
              ),
            );
      },
    );
  }
}
