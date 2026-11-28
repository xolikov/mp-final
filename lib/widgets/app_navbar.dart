import 'package:flutter/material.dart';
import '../app_routes.dart';
import '../theme/app_theme.dart';

class AppNavbar extends StatelessWidget implements PreferredSizeWidget {
  const AppNavbar({
    super.key,
    required this.activeTab,
  });

  final int activeTab;

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: AppColors.black,
      titleSpacing: 16,
      title: Row(
        children: [
          RichText(
            text: const TextSpan(
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: AppColors.surface,
              ),
              children: [
                TextSpan(text: 'Sartarosh'),
                TextSpan(
                  text: 'Go',
                  style: TextStyle(color: AppColors.pinkAccent),
                ),
              ],
            ),
          ),
          const Spacer(),
          _NavTab(
            label: 'Sartaroshlar',
            active: activeTab == 0,
            onTap: () {
              if (activeTab != 0) {
                Navigator.pushReplacementNamed(context, AppRoutes.directory);
              }
            },
          ),
          const SizedBox(width: 12),
          _NavTab(
            label: 'Buyurtmalarim',
            active: activeTab == 1,
            onTap: () {
              if (activeTab != 1) {
                Navigator.pushReplacementNamed(context, AppRoutes.myBookings);
              }
            },
          ),
        ],
      ),
      actions: [
        IconButton(
          tooltip: 'AI Maslahatchi',
          icon: const Icon(Icons.auto_awesome_outlined, size: 20),
          onPressed: () => Navigator.pushNamed(context, AppRoutes.aiAdvisor),
        ),
        IconButton(
          tooltip: 'Profil',
          icon: const Icon(Icons.person_outline, size: 20),
          onPressed: () => Navigator.pushNamed(context, AppRoutes.profile),
        ),
      ],
    );
  }
}

class _NavTab extends StatelessWidget {
  const _NavTab({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 56,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: active ? AppColors.pinkAccent : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: active ? AppColors.surface : const Color(0xFFA3A3A3),
          ),
        ),
      ),
    );
  }
}
