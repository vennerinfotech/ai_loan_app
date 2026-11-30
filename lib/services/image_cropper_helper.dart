import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

import '../theme/app_colors.dart';

/// Helper service for consistent, themed image cropping across the whole app.
class ImageCropperHelper {
  ImageCropperHelper._();

  /// Crops an image at [sourcePath] using [ImageCropper] with free-type cropping.
  ///
  /// - Preserves the original file name ([originalFileName]) instead of saving as `image_cropper_...`.
  /// - If [sourcePath] points to a non-image (e.g. .pdf), returns original file.
  /// - Provides 100% free-form cropping with draggable corners on all platforms.
  /// - On any error, gracefully falls back to the original image so workflows never break.
  static Future<XFile?> cropImage({
    required String sourcePath,
    String? originalFileName,
    String title = 'Crop Image',
    bool isProfile = false,
  }) async {
    final lower = sourcePath.toLowerCase();
    // Do not attempt to crop PDFs
    if (lower.endsWith('.pdf')) {
      return XFile(sourcePath, name: originalFileName);
    }

    // Determine original name from argument or path basename
    final String resolvedOriginalName = originalFileName?.isNotEmpty == true
        ? originalFileName!
        : sourcePath.split(RegExp(r'[/\\]')).last;

    try {
      final croppedFile = await ImageCropper().cropImage(
        sourcePath: sourcePath,
        compressFormat: ImageCompressFormat.jpg,
        compressQuality: 90,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: title,
            toolbarColor: AppColors.navy,
            toolbarWidgetColor: Colors.white,
            activeControlsWidgetColor: AppColors.primaryPurple,
            initAspectRatio: CropAspectRatioPreset.original,
            lockAspectRatio: false,
            freeStyleCropEnabled: true,
            aspectRatioPresets: const [
              CropAspectRatioPreset.original,
              CropAspectRatioPreset.square,
              CropAspectRatioPreset.ratio3x2,
              CropAspectRatioPreset.ratio4x3,
              CropAspectRatioPreset.ratio16x9,
            ],
          ),
          IOSUiSettings(
            title: title,
            doneButtonTitle: 'Done',
            cancelButtonTitle: 'Cancel',
            aspectRatioLockEnabled: false,
            resetAspectRatioEnabled: true,
            aspectRatioPickerButtonHidden: false,
            resetButtonHidden: false,
            rotateButtonsHidden: false,
            aspectRatioPresets: const [
              CropAspectRatioPreset.original,
              CropAspectRatioPreset.square,
              CropAspectRatioPreset.ratio3x2,
              CropAspectRatioPreset.ratio4x3,
              CropAspectRatioPreset.ratio16x9,
            ],
          ),
        ],
      );

      if (croppedFile != null) {
        try {
          final croppedFileObj = File(croppedFile.path);
          final targetDir = croppedFileObj.parent.path;
          final targetPath = '$targetDir/$resolvedOriginalName';
          final targetFile = File(targetPath);
          if (targetPath != croppedFileObj.path) {
            if (await targetFile.exists()) {
              await targetFile.delete();
            }
            await croppedFileObj.copy(targetPath);
            return XFile(targetPath, name: resolvedOriginalName);
          }
        } catch (e) {
          debugPrint('Notice in renaming cropped image to original name: $e');
        }
        return XFile(croppedFile.path, name: resolvedOriginalName);
      }
      // If user canceled the cropper dialog, return null
      return null;
    } catch (e) {
      debugPrint('ImageCropper error: $e');
      // Graceful fallback to original image so app never crashes
      return XFile(sourcePath, name: resolvedOriginalName);
    }
  }
}
