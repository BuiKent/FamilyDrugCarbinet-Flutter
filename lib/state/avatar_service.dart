import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:path_provider/path_provider.dart';

/// Centralized Avatar Service
/// 
/// Manages avatar file for the current user.
/// Notifies listeners when avatar changes for sync across screens.
class AvatarService extends ChangeNotifier {
  static final AvatarService _instance = AvatarService._internal();
  factory AvatarService() => _instance;
  AvatarService._internal();

  File? _avatarFile;
  String? _currentEmail;
  int _version = 0; // Used to force image cache refresh

  File? get avatarFile => _avatarFile;
  int get version => _version;

  /// Load avatar for user email
  Future<void> loadAvatar(String? email) async {
    if (email == null || email.isEmpty) {
      _avatarFile = null;
      _currentEmail = null;
      notifyListeners();
      return;
    }

    _currentEmail = email;
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/avatar_$email.jpg');
    
    if (await file.exists()) {
      _avatarFile = file;
      // Clear cache for this specific file
      _clearImageCache(file);
    } else {
      _avatarFile = null;
    }
    notifyListeners();
  }

  /// Save new avatar - deletes old file first to avoid cache issues
  Future<File?> saveAvatar(String? email, File newImageFile) async {
    if (email == null || email.isEmpty) return null;

    final dir = await getApplicationDocumentsDirectory();
    final targetPath = '${dir.path}/avatar_$email.jpg';
    final targetFile = File(targetPath);

    // Clear image cache for old file BEFORE deleting
    if (await targetFile.exists()) {
      _clearImageCache(targetFile);
      await targetFile.delete();
    }

    // Copy new file
    final savedFile = await newImageFile.copy(targetPath);
    _avatarFile = savedFile;
    _currentEmail = email;
    _version++; // Increment version to force widget rebuild
    
    // OPTIMIZED: Only clear cache for this specific avatar file
    // instead of clearing the entire app's image cache
    // This preserves cached icons, banners, and other UI images
    _clearImageCache(savedFile);
    
    notifyListeners();
    return savedFile;

  }

  /// Clear image cache for a specific file
  void _clearImageCache(File file) {
    final provider = FileImage(file);
    provider.evict();
    PaintingBinding.instance.imageCache.evict(provider);
  }

  /// Clear current avatar
  void clear() {
    _avatarFile = null;
    _currentEmail = null;
    notifyListeners();
  }
}
