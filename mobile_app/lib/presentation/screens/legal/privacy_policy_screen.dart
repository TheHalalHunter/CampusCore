import 'package:flutter/material.dart';
import '../../../app/theme/app_theme.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Privacy Policy'),
        backgroundColor: AppColors.navyDark,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Heading('Privacy Policy'),
            _Sub('Effective Date: January 1, 2025'),
            SizedBox(height: 20),

            _Body(
              'CampusCore ("we", "our", or "us") is committed to protecting your privacy. '
              'This Privacy Policy explains how we collect, use, store, and protect your personal '
              'information when you use the CampusCore platform ("Service"). By using CampusCore, '
              'you agree to the practices described in this policy.',
            ),
            SizedBox(height: 28),

            _SectionTitle('1. Information We Collect'),
            _Body('We collect the following categories of personal data:'),
            SizedBox(height: 8),
            _Bullet('Identity data: full name, email address, and profile photo.'),
            _Bullet('Academic data: university, department, academic level (100L–500L), and GPA records you enter.'),
            _Bullet('Content data: study resources you upload, questions and answers you post, and discussion contributions.'),
            _Bullet('Usage data: pages visited, features used, and time spent on the platform, collected automatically.'),
            _Bullet('Device data: IP address, device type, and operating system for security and analytics purposes.'),
            SizedBox(height: 28),

            _SectionTitle('2. How We Use Your Information'),
            _Body('We use the data we collect to:'),
            SizedBox(height: 8),
            _Bullet('Provide and improve academic features such as the resource library, Q&A community, GPA calculator, and AI assistant.'),
            _Bullet('Facilitate connections between students in the same department.'),
            _Bullet('Send account-related emails such as email verification, password resets, and notifications.'),
            _Bullet('Moderate content and enforce our Academic Integrity Policy.'),
            _Bullet('Analyse platform usage to improve the user experience.'),
            _Bullet('Comply with legal obligations under Nigerian law.'),
            SizedBox(height: 28),

            _SectionTitle('3. Data Storage and Security'),
            _Body(
              'Your data is stored using the following services:\n\n'
              '• Authentication credentials are managed by Firebase Authentication (Google LLC).\n'
              '• Profile data, academic records, posts, and resources are stored in a PostgreSQL database '
              'hosted on Supabase, with servers located in accordance with their data-residency terms.\n'
              '• Transactional emails (verification, notifications) are sent via Brevo (formerly Sendinblue).\n\n'
              'We apply industry-standard security measures including encrypted connections (HTTPS/TLS), '
              'access controls, and secure token handling.',
            ),
            SizedBox(height: 28),

            _SectionTitle('4. Data Sharing'),
            _Body(
              'We do not sell, rent, or trade your personal information to third parties. '
              'We share your data only with the third-party service providers listed above (Firebase, Supabase, '
              'Brevo) solely to operate the platform.',
            ),
            SizedBox(height: 28),

            _SectionTitle('5. Your Rights'),
            _Body('As a CampusCore user, you have the right to:'),
            SizedBox(height: 8),
            _Bullet('Access the personal data we hold about you.'),
            _Bullet('Request correction of inaccurate or incomplete data.'),
            _Bullet('Request deletion of your account and associated personal data.'),
            _Bullet('Withdraw consent where processing is based on consent.'),
            _Body(
              '\nTo exercise any of these rights, contact us at campuscore8@gmail.com. '
              'We will respond within 30 days.',
            ),
            SizedBox(height: 28),

            _SectionTitle('6. Data Retention'),
            _Body(
              'We retain your data for as long as your account is active or as needed to provide the Service. '
              'If you delete your account, we will delete or anonymise your personal data within 30 days, '
              'except where retention is required by law.',
            ),
            SizedBox(height: 28),

            _SectionTitle('7. Children\'s Privacy'),
            _Body(
              'CampusCore is intended for university students who are typically 16 years of age or older. '
              'We do not knowingly collect personal data from children under 13.',
            ),
            SizedBox(height: 28),

            _SectionTitle('8. Nigerian Data Protection Regulation (NDPR)'),
            _Body(
              'CampusCore operates in compliance with the Nigeria Data Protection Regulation (NDPR) issued '
              'by the National Information Technology Development Agency (NITDA) and the Nigeria Data '
              'Protection Act 2023.',
            ),
            SizedBox(height: 28),

            _SectionTitle('9. Changes to This Policy'),
            _Body(
              'We may update this Privacy Policy from time to time. When we do, we will update the '
              '"Effective Date" at the top of this page and, where appropriate, notify you by email.',
            ),
            SizedBox(height: 28),

            _SectionTitle('10. Contact Us'),
            _Body(
              'If you have questions about this Privacy Policy, please contact us:\n\nEmail: campuscore8@gmail.com',
            ),
            SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

// ── Typography widgets ────────────────────────────────────────────────────────

class _Heading extends StatelessWidget {
  final String text;
  const _Heading(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w800,
        color: AppColors.textPrimary,
        fontFamily: 'Nunito',
      ),
    );
  }
}

class _Sub extends StatelessWidget {
  final String text;
  const _Sub(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        color: AppColors.textHint,
        fontFamily: 'Nunito',
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: AppColors.primary,
          fontFamily: 'Nunito',
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  final String text;
  const _Body(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        height: 1.65,
        color: AppColors.textSecondary,
        fontFamily: 'Nunito',
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  final String text;
  const _Bullet(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
                fontFamily: 'Nunito',
              )),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                height: 1.6,
                color: AppColors.textSecondary,
                fontFamily: 'Nunito',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
