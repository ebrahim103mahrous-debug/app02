import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:uuid/uuid.dart';
import 'dart:io';

class StorageService {
  final SupabaseClient _client = Supabase.instance.client;
  final ImagePicker _picker = ImagePicker();
  final Uuid _uuid = const Uuid();

  // Pick image from gallery
  Future<File?> pickImageFromGallery() async {
    final XFile? picked = await _picker.pickImage(
      source: ImageSource.gallery, maxWidth: 1080, imageQuality: 85);
    return picked == null ? null : File(picked.path);
  }

  // Pick image from camera
  Future<File?> pickImageFromCamera() async {
    final XFile? picked = await _picker.pickImage(
      source: ImageSource.camera, maxWidth: 1080, imageQuality: 85);
    return picked == null ? null : File(picked.path);
  }

  // Pick any file (works on web too)
  Future<PlatformFile?> pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.any,
      withData: true, // مهم للويب
    );
    if (result == null || result.files.isEmpty) return null;
    return result.files.first;
  }

  // Upload avatar
  Future<String> uploadAvatar(String userId, File file) async {
    final ext = file.path.split('.').last;
    final path = '$userId/avatar_${DateTime.now().millisecondsSinceEpoch}.$ext';
    await _client.storage.from('avatars').upload(path, file,
        fileOptions: const FileOptions(upsert: true));
    return _client.storage.from('avatars').getPublicUrl(path);
  }

  // Upload file bytes to chat-files (web compatible)
  Future<String> uploadFileBytes(
      String userId, Uint8List bytes, String fileName,
      {String contentType = 'application/octet-stream'}) async {
    final ext = fileName.contains('.') ? fileName.split('.').last : 'bin';
    final path = '$userId/${_uuid.v4()}.$ext';
    await _client.storage.from('chat-files').uploadBinary(
      path, bytes,
      fileOptions: FileOptions(upsert: false, contentType: contentType),
    );
    return await _client.storage
        .from('chat-files')
        .createSignedUrl(path, 60 * 60 * 24 * 7);
  }

  // Upload audio bytes (webm from recorder)
  Future<String> uploadAudioBytes(String userId, Uint8List bytes) async {
    final path = '$userId/${_uuid.v4()}.webm';
    await _client.storage.from('chat-files').uploadBinary(
      path, bytes,
      fileOptions: const FileOptions(upsert: false, contentType: 'audio/webm'),
    );
    return await _client.storage
        .from('chat-files')
        .createSignedUrl(path, 60 * 60 * 24 * 7);
  }

  // Determine content type from extension
  String getContentType(String fileName) {
    final ext = fileName.split('.').last.toLowerCase();
    const types = {
      'jpg': 'image/jpeg', 'jpeg': 'image/jpeg', 'png': 'image/png',
      'gif': 'image/gif', 'webp': 'image/webp',
      'pdf': 'application/pdf', 'doc': 'application/msword',
      'docx': 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
      'xls': 'application/vnd.ms-excel', 'xlsx': 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      'mp4': 'video/mp4', 'mp3': 'audio/mpeg', 'webm': 'audio/webm',
    };
    return types[ext] ?? 'application/octet-stream';
  }

  bool isImageFile(String fileName) {
    final ext = fileName.split('.').last.toLowerCase();
    return ['jpg', 'jpeg', 'png', 'gif', 'webp'].contains(ext);
  }
}
