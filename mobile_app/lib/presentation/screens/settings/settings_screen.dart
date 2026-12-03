import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/router/app_router.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.navyDark,
        foregroundColor: Colors.white,
        title: const Text(
          'Settings',
          style: TextStyle(
            fontFamily: 'Nunito',
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Support & Help ──────────────────────────────────────────────
          _SectionCard(
            title: 'Support & Help',
            icon: Icons.help_outline,
            children: [
              _SettingsTile(
                icon: Icons.email_outlined,
                title: 'Contact Support',
                subtitle: 'Get help or report an issue',
                onTap: () => _launchEmail(context),
              ),
              const Divider(height: 1, indent: 56),
              _SettingsTile(
                icon: Icons.bug_report_outlined,
                title: 'Report a Bug',
                subtitle: 'Help us improve CampusCore',
                onTap: () => _launchEmail(context, subject: 'Bug Report'),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // ── Follow Us ───────────────────────────────────────────────────
          const _SectionCard(
            title: 'Follow Us',
            icon: Icons.share_outlined,
            children: [
              _SettingsTile(
                icon: Icons.facebook_outlined,
                title: 'Facebook',
                subtitle: 'Coming soon',
                onTap: null,
              ),
              Divider(height: 1, indent: 56),
              _SettingsTile(
                icon: Icons.send_outlined,
                title: 'Twitter / X',
                subtitle: 'Coming soon',
                onTap: null,
              ),
              Divider(height: 1, indent: 56),
              _SettingsTile(
                icon: Icons.photo_camera_outlined,
                title: 'Instagram',
                subtitle: 'Coming soon',
                onTap: null,
              ),
            ],
          ),          const SizedBox(height: 16),

          // ── Legal & About ───────────────────────────────────────────────
          _SectionCard(
            title: 'About',
            icon: Icons.info_outline,
            children: [
              const _SettingsTile(
                icon: Icons.info_outlined,
                title: 'Version',
                subtitle: '1.0.0',
                showArrow: false,
                onTap: null,
              ),
              const Divider(height: 1, indent: 56),
              _SettingsTile(
                icon: Icons.privacy_tip_outlined,
                title: 'Privacy Policy',
                onTap: () {
                  Navigator.of(context).pop();
                  context.go(AppRoutes.privacyPolicy);
                },
              ),
              const Divider(height: 1, indent: 56),
              _SettingsTile(
                icon: Icons.description_outlined,
                title: 'Terms of Service',
                onTap: () {
                  Navigator.of(context).pop();
                  context.go(AppRoutes.termsOfService);
                },
              ),
            ],
          ),

          const SizedBox(height: 32),

          // ── Footer ──────────────────────────────────────────────────────
          Center(
            child: Column(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Center(
                    child: Text(
                      'C',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Nunito',
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                RichText(
                  text: const TextSpan(children: [
                    TextSpan(
                      text: 'Campus',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Nunito',
                      ),
                    ),
                    TextSpan(
                      text: 'Core',
                      style: TextStyle(
                        color: AppColors.coreBlue,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Nunito',
                      ),
                    ),
                  ]),
                ),
                const SizedBox(height: 4),
                const Text(
                  'LEARN  •  CONNECT  •  ACHIEVE',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10,
                    letterSpacing: 2,
                    fontFamily: 'Nunito',
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  '© 2026 CampusCore. All rights reserved.',
                  style: TextStyle(
                    color: AppColors.textHint,
                    fontSize: 12,
                    fontFamily: 'Nunito',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Future<void> _launchEmail(BuildContext context, {String? subject}) async {
    final uri = Uri(
      scheme: 'mailto',
      path: 'campuscore8@gmail.com',
      query: subject != null ? 'subject=${Uri.encodeComponent(subject)}' : null,
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Could not open email app. Please email: campuscore8@gmail.com'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }
}

// ── Section Card ──────────────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Icon(icon, color: AppColors.primary, size: 20),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Nunito',
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          ...children,
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}

// ── Settings Tile ─────────────────────────────────────────────────────────────

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool showArrow;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.showArrow = true,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: AppColors.primary, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 14,
          fontFamily: 'Nunito',
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle!,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                fontFamily: 'Nunito',
              ),
            )
          : null,
      trailing: showArrow && onTap != null
          ? const Icon(Icons.arrow_forward_ios, size: 14,
              color: AppColors.textSecondary)
          : null,
      enabled: onTap != null,
      onTap: onTap,
    );
  }
}
