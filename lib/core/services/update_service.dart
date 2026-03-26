import 'dart:io';
import 'package:flutter/material.dart';
import 'package:in_app_update/in_app_update.dart';

/// Service to handle Play Store in-app updates
class UpdateService {
  UpdateService._();

  static AppUpdateInfo? _updateInfo;

  /// Check if update is available from Play Store
  /// Returns true if update is available
  static Future<bool> checkForUpdate() async {
    // Only works on Android
    if (!Platform.isAndroid) return false;

    try {
      _updateInfo = await InAppUpdate.checkForUpdate();
      return _updateInfo?.updateAvailability ==
          UpdateAvailability.updateAvailable;
    } catch (e) {
      debugPrint('Update check failed: $e');
      return false;
    }
  }

  /// Start flexible update (downloads in background, user can continue using app)
  static Future<void> startFlexibleUpdate() async {
    if (!Platform.isAndroid || _updateInfo == null) return;

    try {
      await InAppUpdate.startFlexibleUpdate();
      // After download completes, complete the update
      await InAppUpdate.completeFlexibleUpdate();
    } catch (e) {
      debugPrint('Flexible update failed: $e');
    }
  }

  /// Start immediate update (blocks app until update is installed)
  static Future<void> startImmediateUpdate() async {
    if (!Platform.isAndroid || _updateInfo == null) return;

    try {
      await InAppUpdate.performImmediateUpdate();
    } catch (e) {
      debugPrint('Immediate update failed: $e');
    }
  }

  /// Show update dialog and handle user choice
  static Future<void> showUpdateDialog(BuildContext context) async {
    final hasUpdate = await checkForUpdate();
    if (!hasUpdate || !context.mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.system_update, color: Colors.blue),
            SizedBox(width: 12),
            Text('Update Available'),
          ],
        ),
        content: const Text(
          'A new version of Do Verify is available. Update now for the latest features and improvements.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Later'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              startFlexibleUpdate();
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  /// Check and prompt for update (call this on app start)
  static Future<void> checkAndPromptUpdate(BuildContext context) async {
    // Small delay to let the app fully load
    await Future.delayed(const Duration(seconds: 2));

    if (!context.mounted) return;

    final hasUpdate = await checkForUpdate();
    if (hasUpdate && context.mounted) {
      showUpdateDialog(context);
    }
  }
}
