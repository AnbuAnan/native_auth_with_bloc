import 'package:flutter/material.dart';

import '../core/theme.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key, required this.onLock});
  final VoidCallback onLock;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Column(
              children: [
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.15),
                    border: Border.all(
                      color: AppColors.primary.withOpacity(0.35),
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Text(
                      'B',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Bloc Explorer',
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Text(
                  '@bloc_showcase',
                  style: TextStyle(color: AppColors.textDim, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _infoCard([
            _infoRow(Icons.email_outlined, 'explorer@blocshowcase.dev'),
            _infoRow(Icons.badge_outlined, 'Role: App Owner'),
            _infoRow(Icons.calendar_today_outlined, 'Member since 2026'),
            _infoRow(Icons.storage_outlined, 'Profile data is stored on-device, no account/API'),
          ]),
          const SizedBox(height: 24),
          Center(
            child: ElevatedButton.icon(
              onPressed: onLock,
              icon: const Icon(Icons.lock_outline),
              label: const Text('Lock'),
            ),
          ),
          const SizedBox(height: 8),
          const Center(
            child: Text(
              'Dispatches AuthLoggedOut() and returns to the lock screen.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoCard(List<Widget> children) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.surface,
      border: Border.all(color: AppColors.border),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(children: children),
  );

  Widget _infoRow(IconData icon, String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textMuted),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text, style: const TextStyle(color: AppColors.textDim)),
        ),
      ],
    ),
  );
}
