import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../core/theme.dart';

// ============================================================
// USER AVATAR WIDGET
// ============================================================
class UserAvatar extends StatelessWidget {
  final String? avatarUrl;
  final String initials;
  final double radius;
  final bool isOnline;

  const UserAvatar({
    super.key,
    this.avatarUrl,
    required this.initials,
    this.radius = 24,
    this.isOnline = false,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        CircleAvatar(
          radius: radius,
          backgroundColor: AppTheme.primary.withValues(alpha: 0.2),
          child: avatarUrl != null && avatarUrl!.isNotEmpty
              ? ClipOval(
                  child: CachedNetworkImage(
                    imageUrl: avatarUrl!,
                    width: radius * 2,
                    height: radius * 2,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => _buildInitials(),
                    errorWidget: (context, url, error) => _buildInitials(),
                  ),
                )
              : _buildInitials(),
        ),
        if (isOnline)
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: radius * 0.5,
              height: radius * 0.5,
              decoration: BoxDecoration(
                color: AppTheme.success,
                shape: BoxShape.circle,
                border: Border.all(color: AppTheme.bgPrimary, width: 1.5),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildInitials() {
    return Text(
      initials,
      style: TextStyle(
        color: AppTheme.primaryLight,
        fontWeight: FontWeight.w700,
        fontSize: radius * 0.55,
      ),
    );
  }
}
