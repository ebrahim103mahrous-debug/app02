import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/storage_service.dart';
import '../../core/theme.dart';
import '../../widgets/user_avatar.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _usernameController = TextEditingController();
  final _bioController = TextEditingController();
  final _storageService = StorageService();
  bool _isEditing = false;
  bool _isSaving = false;
  File? _selectedImage;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().currentUser;
    _usernameController.text = user?.username ?? '';
    _bioController.text = user?.bio ?? '';
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.bgCard,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          Container(width: 40, height: 4, color: AppTheme.border,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(2))),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined, color: AppTheme.primary),
            title: const Text('من المعرض', style: TextStyle(color: AppTheme.textPrimary)),
            onTap: () async {
              Navigator.pop(context);
              final file = await _storageService.pickImageFromGallery();
              if (file != null) setState(() => _selectedImage = file);
            },
          ),
          ListTile(
            leading: const Icon(Icons.camera_alt_outlined, color: AppTheme.primary),
            title: const Text('من الكاميرا', style: TextStyle(color: AppTheme.textPrimary)),
            onTap: () async {
              Navigator.pop(context);
              final file = await _storageService.pickImageFromCamera();
              if (file != null) setState(() => _selectedImage = file);
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Future<void> _saveProfile() async {
    setState(() => _isSaving = true);
    final auth = context.read<AuthProvider>();
    String? avatarUrl;

    try {
      if (_selectedImage != null) {
        avatarUrl = await _storageService.uploadAvatar(
          auth.currentUser?.id ?? '', _selectedImage!);
      }

      await auth.updateProfile(
        username: _usernameController.text.trim(),
        bio: _bioController.text.trim(),
        avatarUrl: avatarUrl,
      );

      if (mounted) {
        setState(() => _isEditing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم تحديث الملف الشخصي'),
              backgroundColor: AppTheme.success),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('فشل تحديث الملف الشخصي'),
              backgroundColor: AppTheme.error),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_ios_rounded,
                          color: AppTheme.textPrimary),
                    ),
                    const Expanded(
                      child: Text('الملف الشخصي',
                          style: TextStyle(
                              fontSize: 20, fontWeight: FontWeight.w600,
                              color: AppTheme.textPrimary)),
                    ),
                    TextButton(
                      onPressed: () {
                        if (_isEditing) {
                          _saveProfile();
                        } else {
                          setState(() => _isEditing = true);
                        }
                      },
                      child: _isSaving
                          ? const SizedBox(width: 20, height: 20,
                              child: CircularProgressIndicator(
                                  color: AppTheme.primary, strokeWidth: 2))
                          : Text(_isEditing ? 'حفظ' : 'تعديل',
                              style: const TextStyle(
                                  color: AppTheme.primaryLight,
                                  fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      // Avatar
                      GestureDetector(
                        onTap: _isEditing ? _pickImage : null,
                        child: Stack(
                          children: [
                            _selectedImage != null
                                ? CircleAvatar(
                                    radius: 55,
                                    backgroundImage: FileImage(_selectedImage!),
                                  )
                                : UserAvatar(
                                    avatarUrl: user?.avatarUrl,
                                    initials: user?.initials ?? 'U',
                                    radius: 55,
                                  ),
                            if (_isEditing)
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: Container(
                                  width: 32,
                                  height: 32,
                                  decoration: const BoxDecoration(
                                    gradient: AppTheme.primaryGradient,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.camera_alt_rounded,
                                      color: Colors.white, size: 18),
                                ),
                              ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Info Card
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppTheme.bgCard,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: Column(
                          children: [
                            _buildInfoRow(
                              label: 'الاسم',
                              controller: _usernameController,
                              icon: Icons.person_outlined,
                              isEditing: _isEditing,
                              value: user?.username ?? '',
                            ),
                            const Divider(color: AppTheme.divider, height: 24),
                            _buildInfoRow(
                              label: 'رقم الهاتف',
                              controller: null,
                              icon: Icons.phone_outlined,
                              isEditing: false,
                              value: user?.phone ?? '',
                            ),
                            const Divider(color: AppTheme.divider, height: 24),
                            _buildInfoRow(
                              label: 'النبذة',
                              controller: _bioController,
                              icon: Icons.info_outline_rounded,
                              isEditing: _isEditing,
                              value: (user?.bio == null || user!.bio.isEmpty) ? 'لا توجد نبذة' : user.bio,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 32),

                      // Logout Button
                      GestureDetector(
                        onTap: () async {
                          final router = GoRouter.of(context);
                          await auth.logout();
                          router.go('/login');
                        },
                        child: Container(
                          height: 52,
                          decoration: BoxDecoration(
                            color: AppTheme.error.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppTheme.error.withValues(alpha: 0.3)),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.logout_rounded, color: AppTheme.error),
                              SizedBox(width: 8),
                              Text('تسجيل الخروج',
                                  style: TextStyle(
                                      color: AppTheme.error,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required String label,
    required TextEditingController? controller,
    required IconData icon,
    required bool isEditing,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppTheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: AppTheme.primary, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(
                      color: AppTheme.textMuted, fontSize: 11)),
              const SizedBox(height: 4),
              isEditing && controller != null
                  ? TextField(
                      controller: controller,
                      style: const TextStyle(
                          color: AppTheme.textPrimary, fontSize: 15),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        filled: false,
                        contentPadding: EdgeInsets.zero,
                        isDense: true,
                      ),
                    )
                  : Text(value,
                      style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ],
    );
  }
}
