import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

/// Firebase Storage Service
/// Handles file uploads and downloads (images, documents, etc.)
class FirebaseStorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Upload a file to Firebase Storage
  /// Returns the download URL of the uploaded file
  Future<String> uploadFile(File file, String path) async {
    try {
      final ref = _storage.ref().child(path);
      final uploadTask = await ref.putFile(file);
      final downloadUrl = await uploadTask.ref.getDownloadURL();
      return downloadUrl;
    } on FirebaseException catch (e) {
      throw 'Upload failed: ${e.message}';
    }
  }

  /// Upload a profile picture
  Future<String> uploadProfilePicture(File imageFile, String userId) async {
    final path = 'profile_pictures/$userId/${DateTime.now().millisecondsSinceEpoch}.jpg';
    return await uploadFile(imageFile, path);
  }

  /// Upload a task attachment
  Future<String> uploadTaskAttachment(File file, String taskId) async {
    final extension = file.path.split('.').last;
    final path = 'task_attachments/$taskId/${DateTime.now().millisecondsSinceEpoch}.$extension';
    return await uploadFile(file, path);
  }

  /// Delete a file from Firebase Storage
  Future<void> deleteFile(String fileUrl) async {
    try {
      final ref = _storage.refFromURL(fileUrl);
      await ref.delete();
    } on FirebaseException catch (e) {
      throw 'Delete failed: ${e.message}';
    }
  }

  /// Get download URL for a file
  Future<String> getDownloadUrl(String path) async {
    try {
      final ref = _storage.ref().child(path);
      return await ref.getDownloadURL();
    } on FirebaseException catch (e) {
      throw 'Failed to get download URL: ${e.message}';
    }
  }

  /// Upload file with progress tracking
  Stream<double> uploadFileWithProgress(File file, String path) {
    final ref = _storage.ref().child(path);
    final uploadTask = ref.putFile(file);

    return uploadTask.snapshotEvents.map((snapshot) {
      return snapshot.bytesTransferred / snapshot.totalBytes;
    });
  }
}
