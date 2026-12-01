import 'package:flutter/material.dart';
import '../../../app/theme/app_theme.dart';

class TermsOfServiceScreen extends StatelessWidget {
  const TermsOfServiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Terms of Service'),
        backgroundColor: AppColors.navyDark,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Heading('Terms of Service'),
                _Sub('Effective Date: January 1, 2025'),
                SizedBox(height: 24),

                _Body(
                  'Welcome to CampusCore. These Terms of Service ("Terms") govern your access to and use of '
                  'the CampusCore platform ("Service") operated by the CampusCore team. By creating an account '
                  'or using the Service, you agree to be bound by these Terms. If you do not agree, do not use CampusCore.',
                ),
                SizedBox(height: 32),

                _SectionTitle('1. Eligibility'),
                _Body(
                  'CampusCore is designed for students enrolled at Nigerian universities. By registering, '
                  'you confirm that you are a current or prospective university student in Nigeria and that '
                  'all information you provide is accurate. We reserve the right to verify eligibility and '
                  'suspend accounts that do not meet these criteria.',
                ),
                SizedBox(height: 32),

                _SectionTitle('2. Academic Integrity Policy'),
                _Body(
                  'CampusCore is an educational platform built on the principle of academic honesty. You agree:',
                ),
                SizedBox(height: 8),
                _Bullet('Not to use the platform to cheat in examinations, coursework, or any graded academic activity.'),
                _Bullet('Not to submit, share, or solicit answers to live or ongoing examination questions.'),
                _Bullet('Not to plagiarise the work of others when uploading resources or posting content.'),
                _Bullet('Not to misrepresent AI-generated content as your own original academic work.'),
                _Body(
                  '\nViolation of this policy may result in immediate account suspension and notification '
                  'to your institution where required by law.',
                ),
                SizedBox(height: 32),

                _SectionTitle('3. Acceptable Use'),
                _Body('You agree not to use CampusCore to:'),
                SizedBox(height: 8),
                _Bullet('Harass, threaten, bully, or intimidate other users.'),
                _Bullet('Post spam, unsolicited advertisements, or repetitive content.'),
                _Bullet('Upload or share malicious code, viruses, or harmful software.'),
                _Bullet('Impersonate another person or misrepresent your identity or affiliation.'),
                _Bullet('Scrape, copy, or systematically extract platform data without written permission.'),
                _Bullet('Use the Service for any unlawful purpose under Nigerian or applicable international law.'),
                SizedBox(height: 32),

                _SectionTitle('4. Resource Sharing Rules'),
                _Body(
                  'CampusCore allows students to share academic resources such as lecture notes, past questions, '
                  'and study materials. By uploading content, you confirm that:',
                ),
                SizedBox(height: 8),
                _Bullet('The content is your original work, or you have explicit permission from the copyright owner to share it.'),
                _Bullet('You have properly attributed any third-party material included in your upload.'),
                _Bullet('The content does not violate any law, including copyright, defamation, or privacy laws.'),
                _Body(
                  '\nAll submitted resources go through a moderation review before becoming publicly visible. '
                  'We reserve the right to reject or remove any content that violates these rules.',
                ),
                SizedBox(height: 32),

                _SectionTitle('5. AI Assistant Usage'),
                _Body(
                  'CampusCore includes an AI-powered study assistant. You agree to use the AI assistant for '
                  'educational purposes only. Specifically, you agree:',
                ),
                SizedBox(height: 8),
                _Bullet('Not to submit live or ongoing examination questions to the AI assistant.'),
                _Bullet('Not to use AI-generated answers to fulfil graded academic submissions without disclosure.'),
                _Bullet('To exercise independent judgement when using AI outputs — CampusCore does not guarantee accuracy.'),
                _Body(
                  '\nThe AI assistant is designed to detect exam-related prompts and will decline to assist with them.',
                ),
                SizedBox(height: 32),

                _SectionTitle('6. Account Termination'),
                _Body('We may suspend or permanently terminate your account if you:'),
                SizedBox(height: 8),
                _Bullet('Violate any part of these Terms.'),
                _Bullet('Engage in academic dishonesty as described in Section 2.'),
                _Bullet('Provide false registration information.'),
                _Bullet('Engage in conduct that harms other users or the platform.'),
                _Body(
                  '\nYou may also delete your account at any time from the profile settings. '
                  'Upon termination, your access to the Service ends and your personal data will be '
                  'handled in accordance with our Privacy Policy.',
                ),
                SizedBox(height: 32),

                _SectionTitle('7. Intellectual Property'),
                _Body(
                  'The CampusCore brand, logo, design, and original platform content are the property of the '
                  'CampusCore team. User-submitted content remains the property of the submitting user; by '
                  'uploading content, you grant CampusCore a non-exclusive, royalty-free licence to display '
                  'and distribute that content within the platform for educational purposes.',
                ),
                SizedBox(height: 32),

                _SectionTitle('8. Limitation of Liability'),
                _Body(
                  'To the maximum extent permitted by applicable law, CampusCore and its team shall not be '
                  'liable for any indirect, incidental, special, consequential, or punitive damages arising '
                  'from your use of the Service. CampusCore is provided "as is" and we make no warranties '
                  'regarding the accuracy, reliability, or completeness of any content on the platform, '
                  'including AI-generated responses.',
                ),
                SizedBox(height: 32),

                _SectionTitle('9. Governing Law'),
                _Body(
                  'These Terms are governed by and construed in accordance with the laws of the Federal '
                  'Republic of Nigeria. Any disputes arising from or relating to these Terms shall be '
                  'subject to the exclusive jurisdiction of the competent courts of Nigeria.',
                ),
                SizedBox(height: 32),

                _SectionTitle('10. Changes to These Terms'),
                _Body(
                  'We may revise these Terms from time to time. We will notify you of material changes by '
                  'email or through an in-app notice. Your continued use of CampusCore after changes take '
                  'effect constitutes acceptance of the revised Terms.',
                ),
                SizedBox(height: 32),

                _SectionTitle('11. Contact Us'),
                _Body(
                  'If you have questions about these Terms, please contact us:\n\nEmail: campuscore8@gmail.com',
                ),
                SizedBox(height: 48),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Shared typography widgets ─────────────────────────────────────────────────

class _Heading extends StatelessWidget {
  final String text;
  const _Heading(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 28,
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
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 18,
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
        fontSize: 15,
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
                fontSize: 15,
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
                fontFamily: 'Nunito',
              )),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 15,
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
