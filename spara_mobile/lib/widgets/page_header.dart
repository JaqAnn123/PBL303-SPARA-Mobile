import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'profile_avatar_menu.dart';

/// Header seragam untuk halaman Pencarian dan Riwayat Peminjaman.
class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.brandLabel = 'SPARA MOBILE',
    this.logoPath = 'lib/assets/images/logo_spara/logo_gelap.png',
    this.logoSize = 48,
    this.showProfileMenu = true,
    this.onOpenProfile,
  });

  final String title;
  final String subtitle;
  final String brandLabel;
  final String logoPath;
  final double logoSize;
  final bool showProfileMenu;
  final VoidCallback? onOpenProfile;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.asset(
                logoPath,
                width: logoSize,
                height: logoSize,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => SizedBox(
                  width: logoSize,
                  height: logoSize,
                  child: const Icon(
                    Icons.apartment_outlined,
                    color: AppColors.primary,
                    size: 28,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      brandLabel,
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.7,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                        color: AppColors.textDark,
                      ),
                    ),
                  ],
                ),
              ),
              if (showProfileMenu) ...[
                const SizedBox(width: 10),
                ProfileAvatarMenu(
                  size: 40,
                  onOpenProfile: onOpenProfile,
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textGrey,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}
