import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../constants/app_constants.dart';
import 'helpers.dart';

class ImageService {
  static final ImagePicker _picker = ImagePicker();

  // Request camera permission
  static Future<bool> requestCameraPermission() async {
    try {
      final permission = await Permission.camera.request();
      return permission == PermissionStatus.granted;
    } catch (e) {
      Helpers.debugLog('Error requesting camera permission: $e');
      return false;
    }
  }

  // Request photo library permission
  static Future<bool> requestPhotosPermission() async {
    try {
      final permission = await Permission.photos.request();
      return permission == PermissionStatus.granted;
    } catch (e) {
      Helpers.debugLog('Error requesting photos permission: $e');
      return false;
    }
  }

  // Pick image from gallery
  static Future<File?> pickImageFromGallery({
    int? maxWidth = 800,
    int? maxHeight = 600,
    int imageQuality = 80,
  }) async {
    try {
      // Request permission for photos
      if (!await requestPhotosPermission()) {
        Helpers.debugLog('Photos permission denied');
        return null;
      }

      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: maxWidth?.toDouble(),
        maxHeight: maxHeight?.toDouble(),
        imageQuality: imageQuality,
      );

      if (pickedFile != null) {
        final file = File(pickedFile.path);

        // Check file size
        if (!await _isFileSizeValid(file)) {
          Helpers.debugLog('File size too large');
          return null;
        }

        return file;
      }
      return null;
    } catch (e) {
      Helpers.debugLog('Error picking image from gallery: $e');
      return null;
    }
  }

  // Take photo with camera
  static Future<File?> takePhotoWithCamera({
    int? maxWidth = 800,
    int? maxHeight = 600,
    int imageQuality = 80,
  }) async {
    try {
      // Request permission for camera
      if (!await requestCameraPermission()) {
        Helpers.debugLog('Camera permission denied');
        return null;
      }

      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: maxWidth?.toDouble(),
        maxHeight: maxHeight?.toDouble(),
        imageQuality: imageQuality,
      );

      if (pickedFile != null) {
        final file = File(pickedFile.path);

        // Check file size
        if (!await _isFileSizeValid(file)) {
          Helpers.debugLog('File size too large');
          return null;
        }

        return file;
      }
      return null;
    } catch (e) {
      Helpers.debugLog('Error taking photo with camera: $e');
      return null;
    }
  }

  // Pick multiple images from gallery
  static Future<List<File>> pickMultipleImages({
    int? maxWidth = 800,
    int? maxHeight = 600,
    int imageQuality = 80,
    int maxImages = 5,
  }) async {
    try {
      // Request permission for photos
      if (!await requestPhotosPermission()) {
        Helpers.debugLog('Photos permission denied');
        return [];
      }

      final List<XFile> pickedFiles = await _picker.pickMultiImage(
        maxWidth: maxWidth?.toDouble(),
        maxHeight: maxHeight?.toDouble(),
        imageQuality: imageQuality,
      );

      final List<File> validFiles = [];

      // Limit the number of images
      final limitedFiles = pickedFiles.take(maxImages).toList();

      for (final pickedFile in limitedFiles) {
        final file = File(pickedFile.path);

        // Check file size
        if (await _isFileSizeValid(file)) {
          validFiles.add(file);
        } else {
          Helpers.debugLog('Skipping file due to size: ${pickedFile.name}');
        }
      }

      return validFiles;
    } catch (e) {
      Helpers.debugLog('Error picking multiple images: $e');
      return [];
    }
  }

  // Show image source selection dialog
  static Future<File?> showImageSourceDialog(
    context, {
    bool allowCamera = true,
    bool allowGallery = true,
    int? maxWidth = 800,
    int? maxHeight = 600,
    int imageQuality = 80,
  }) async {
    if (!allowCamera && !allowGallery) {
      return null;
    }

    return showDialog<File?>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Seleccionar imagen'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (allowCamera)
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Tomar foto'),
                onTap: () async {
                  Navigator.of(context).pop();
                  final file = await takePhotoWithCamera(
                    maxWidth: maxWidth,
                    maxHeight: maxHeight,
                    imageQuality: imageQuality,
                  );
                  Navigator.of(context).pop(file);
                },
              ),
            if (allowGallery)
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Seleccionar de galería'),
                onTap: () async {
                  Navigator.of(context).pop();
                  final file = await pickImageFromGallery(
                    maxWidth: maxWidth,
                    maxHeight: maxHeight,
                    imageQuality: imageQuality,
                  );
                  Navigator.of(context).pop(file);
                },
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(null),
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );
  }

  // Check if file size is valid
  static Future<bool> _isFileSizeValid(File file) async {
    try {
      final bytes = await file.length();
      return Helpers.isFileSizeValid(bytes);
    } catch (e) {
      Helpers.debugLog('Error checking file size: $e');
      return false;
    }
  }

  // Get file size in bytes
  static Future<int> getFileSize(File file) async {
    try {
      return await file.length();
    } catch (e) {
      Helpers.debugLog('Error getting file size: $e');
      return 0;
    }
  }

  // Get file size as formatted string
  static Future<String> getFileSizeFormatted(File file) async {
    final bytes = await getFileSize(file);
    return Helpers.formatFileSize(bytes);
  }

  // Check if file exists
  static Future<bool> fileExists(String path) async {
    try {
      final file = File(path);
      return await file.exists();
    } catch (e) {
      Helpers.debugLog('Error checking if file exists: $e');
      return false;
    }
  }

  // Delete file
  static Future<bool> deleteFile(File file) async {
    try {
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (e) {
      Helpers.debugLog('Error deleting file: $e');
      return false;
    }
  }

  // Copy file to app directory
  static Future<File?> copyFileToAppDirectory(File sourceFile, String fileName) async {
    try {
      // This would typically copy to the app's documents directory
      // For now, we'll just return the source file
      return sourceFile;
    } catch (e) {
      Helpers.debugLog('Error copying file: $e');
      return null;
    }
  }

  // Get image dimensions
  static Future<Map<String, int>?> getImageDimensions(File file) async {
    try {
      // This would require additional packages like image or flutter_image_compress
      // For now, return null
      return null;
    } catch (e) {
      Helpers.debugLog('Error getting image dimensions: $e');
      return null;
    }
  }

  // Compress image if needed
  static Future<File?> compressImage(File file, {int quality = 80}) async {
    try {
      // This would require additional packages like flutter_image_compress
      // For now, return the original file
      return file;
    } catch (e) {
      Helpers.debugLog('Error compressing image: $e');
      return null;
    }
  }

  // Validate image file
  static bool isValidImageFile(String path) {
    final extension = path.toLowerCase().split('.').last;
    return ['jpg', 'jpeg', 'png', 'gif', 'webp'].contains(extension);
  }

  // Get image file extension
  static String getFileExtension(String path) {
    return path.split('.').last.toLowerCase();
  }

  // Check camera permission status
  static Future<String> getCameraPermissionStatus() async {
    try {
      final permission = await Permission.camera.status;
      switch (permission) {
        case PermissionStatus.granted:
          return 'Concedido';
        case PermissionStatus.denied:
          return 'Denegado';
        case PermissionStatus.restricted:
          return 'Restringido';
        case PermissionStatus.limited:
          return 'Limitado';
        case PermissionStatus.permanentlyDenied:
          return 'Permanentemente denegado';
        default:
          return 'Desconocido';
      }
    } catch (e) {
      Helpers.debugLog('Error getting camera permission status: $e');
      return 'Error';
    }
  }

  // Check photos permission status
  static Future<String> getPhotosPermissionStatus() async {
    try {
      final permission = await Permission.photos.status;
      switch (permission) {
        case PermissionStatus.granted:
          return 'Concedido';
        case PermissionStatus.denied:
          return 'Denegado';
        case PermissionStatus.restricted:
          return 'Restringido';
        case PermissionStatus.limited:
          return 'Limitado';
        case PermissionStatus.permanentlyDenied:
          return 'Permanentemente denegado';
        default:
          return 'Desconocido';
      }
    } catch (e) {
      Helpers.debugLog('Error getting photos permission status: $e');
      return 'Error';
    }
  }

  // Open app settings
  static Future<bool> openAppSettings() async {
    try {
      return await openAppSettings();
    } catch (e) {
      Helpers.debugLog('Error opening app settings: $e');
      return false;
    }
  }
}