import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/utils/responsive.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isMobile = Responsive.isMobile(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: isMobile
          ? AppBar(
              title: const Text('Settings'),
              backgroundColor: AppColors.navyDark,
            )
          : null,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 16 : 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!isMobile) ...[
                  const Text(
                    'Settings',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Nunito',
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Manage your account and app preferences',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                      fontFamily: 'Nunito',
                    ),
                  ),
                  const SizedBox(height: 32),
                ],

                // ── Support & Help section ────────────────────────────────
                _SectionCard(
                  title: 'Support & Help',
                  icon: Icons.help_outline,
                  children: [
                    _SettingsTile(
                      icon: Icons.email_outlined,
                      title: 'Contact Support',
                      subtitle: 'Get help or report an issue',
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () => _launchEmail(context),
                    ),
                    const Divider(height: 1),
                    _SettingsTile(
                      icon: Icons.bug_report_outlined,
                      title: 'Report a Bug',
                      subtitle: 'Help us improve CampusCore',
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () => _launchEmail(
                        context,
                        subject: 'Bug Report',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // ── Social Media section ──────────────────────────────────
                _SectionCard(
                  title: 'Follow Us',
                  icon: Icons.share_outlined,
                  children: [
                    _SettingsTile(
                      icon: Icons.facebook_outlined,
                      title: 'Facebook',
                      subtitle: 'Coming soon',
                      trailing: const Icon(Icons.launch, size: 16),
                      onTap: null, // Enable when ready: () => _launchUrl('https://facebook.com/campuscore')
                    ),
                    const Divider(height: 1),
                    _SettingsTile(
                      icon: Icons.send_outlined,
                      title: 'Twitter / X',
                      subtitle: 'Coming soon',
                      trailing: const Icon(Icons.launch, size: 16),
                      onTap: null, // Enable when ready: () => _launchUrl('https://twitter.com/campuscore')
                    ),
                    const Divider(height: 1),
                    _SettingsTile(
                      icon: Icons.photo_camera_outlined,
                      title: 'Instagram',
                      subtitle: 'Coming soon',
                      trailing: const Icon(Icons.launch, size: 16),
                      onTap: null, // Enable when ready: () => _launchUrl('https://instagram.com/campuscore')
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // ── About section ─────────────────────────────────────────
                _SectionCard(
                  title: 'About',
                  icon: Icons.info_outline,
                  children: [
                    const _SettingsTile(
                      icon: Icons.info_outlined,
                      title: 'Version',
                      subtitle: '1.0.0',
                      trailing: SizedBox.shrink(),
                    ),
                    const Divider(height: 1),
                    _SettingsTile(
                      icon: Icons.privacy_tip_outlined,
                      title: 'Privacy Policy',
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () => _launchUrl('https://campuscore-5658f.web.app/privacy-policy'),
                    ),
                    const Divider(height: 1),
                    _SettingsTile(
                      icon: Icons.description_outlined,
                      title: 'Terms of Service',
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () => _launchUrl('https://campuscore-5658f.web.app/terms-of-service'),
                    ),
                  ],
                ),

                const SizedBox(height: 32),

                // ── Footer ────────────────────────────────────────────────
                Center(
                  child: Column(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Center(
                          child: Text(
                            'C',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              fontFamily: 'Nunito',
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      RichText(
                        text: const TextSpan(
                          children: [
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
                          ],
                        ),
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
                      const SizedBox(height: 16),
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
              ],
            ),
          ),
        ),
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
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open email app. Please email: campuscore8@gmail.com'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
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
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Icon(icon, color: AppColors.primary, size: 20),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Nunito',
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          ...children,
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
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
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
      trailing: trailing,
      enabled: onTap != null,
      onTap: onTap,
    );
  }
}
