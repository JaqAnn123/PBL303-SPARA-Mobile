import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../pages/login.dart';
import '../services/api_client.dart';
import '../services/notification_center.dart';
import '../services/session.dart';
import '../services/spara_api.dart';
import '../theme/app_colors.dart';

enum _ProfileMenuAction { profile, switchLogin, signOut }

class ProfileAvatarMenu extends StatelessWidget {
  const ProfileAvatarMenu({
    super.key,
    this.user,
    this.size = 42,
    this.borderColor = AppColors.primary,
    this.onOpenProfile,
  });

  final AppUser? user;
  final double size;
  final Color borderColor;
  final VoidCallback? onOpenProfile;

  Future<void> _goToLogin(
    BuildContext context, {
    required bool callLogoutApi,
  }) async {
    if (callLogoutApi) {
      await SparaApi.instance.logout();
    }
    NotificationCenter.instance.stop();
    await Session.instance.clear();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginPage()),
      (_) => false,
    );
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        icon: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.error.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.logout_rounded,
            color: AppColors.error,
            size: 26,
          ),
        ),
        title: const Text(
          'Keluar dari akun?',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        content: const Text(
          'Anda perlu masuk kembali untuk mengakses layanan SPARA Mobile.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.textGrey,
            fontSize: 13.5,
            height: 1.4,
          ),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 44),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              foregroundColor: AppColors.textDark,
              side: const BorderSide(color: Color(0xFFD8E2E0)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Kembali'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 44),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              backgroundColor: AppColors.error,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Ya, keluar'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await _goToLogin(context, callLogoutApi: true);
    }
  }

  Future<void> _handleSelection(
    BuildContext context,
    _ProfileMenuAction action,
  ) async {
    switch (action) {
      case _ProfileMenuAction.profile:
        onOpenProfile?.call();
      case _ProfileMenuAction.switchLogin:
        await _goToLogin(context, callLogoutApi: false);
      case _ProfileMenuAction.signOut:
        await _confirmSignOut(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppUser?>(
      valueListenable: Session.instance.userListenable,
      builder: (context, sessionUser, _) {
        final activeUser = sessionUser ?? user;
        final name = (activeUser?.name.trim().isNotEmpty ?? false)
            ? activeUser!.name.trim()
            : 'Pengguna SPARA';
        final initials = (activeUser?.initials.isNotEmpty ?? false)
            ? activeUser!.initials
            : 'SP';
        final subtitle = activeUser == null
            ? 'Akun SPARA'
            : '${activeUser.roleLabel} · ${activeUser.idNumber}';
        final photoUrl =
            ApiClient.instance.mediaUrl(activeUser?.profilePicture) ?? '';

        return PopupMenuButton<_ProfileMenuAction>(
          key: const ValueKey('header-profile-menu'),
          tooltip: 'Menu akun',
          offset: Offset(0, size + 10),
          color: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          onSelected: (action) => _handleSelection(context, action),
          itemBuilder: (context) => [
            PopupMenuItem<_ProfileMenuAction>(
              enabled: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textGrey,
                    ),
                  ),
                ],
              ),
            ),
            const PopupMenuDivider(height: 8),
            if (onOpenProfile != null)
              const PopupMenuItem<_ProfileMenuAction>(
                value: _ProfileMenuAction.profile,
                child: Row(
                  children: [
                    Icon(
                      Icons.person_outline_rounded,
                      size: 19,
                      color: AppColors.darkTeal,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Lihat Profil',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const PopupMenuItem<_ProfileMenuAction>(
              value: _ProfileMenuAction.switchLogin,
              child: Row(
                children: [
                  Icon(
                    Icons.switch_account_outlined,
                    size: 19,
                    color: AppColors.darkTeal,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Beralih ke Halaman Login',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const PopupMenuItem<_ProfileMenuAction>(
              value: _ProfileMenuAction.signOut,
              child: Row(
                children: [
                  Icon(
                    Icons.logout_rounded,
                    size: 19,
                    color: Color(0xFFB3261E),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Keluar (Sign Out)',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFB3261E),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(
                color: borderColor.withValues(alpha: 0.25),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ClipOval(
              child: SizedBox(
                width: size,
                height: size,
                child: _buildAvatar(photoUrl, initials),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAvatar(String photoUrl, String initials) {
    final fallback = Container(
      color: const Color(0xFFDDF3EF),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
          color: AppColors.darkTeal,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.34,
        ),
      ),
    );
    if (photoUrl.isEmpty) return fallback;
    return Stack(
      fit: StackFit.expand,
      children: [
        fallback,
        Image.network(
          photoUrl,
          fit: BoxFit.cover,
          webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
      ],
    );
  }
}
