import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/snackbar_utils.dart';
import '../../../providers/profile_provider.dart';

class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProfileProvider>().fetchSupport();
    });
  }

  Future<void> _launch(String urlString) async {
    try {
      final uri = Uri.parse(urlString);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        SnackbarUtils.showError(context, 'Could not open link: $urlString');
      }
    } catch (e) {
      SnackbarUtils.showError(context, 'Unable to open application');
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileP = context.watch<ProfileProvider>();
    final support = profileP.support;

    final whatsappNumber = support?.whatsapp;
    final telegramLink = support?.telegram;
    final hotlinePhone = support?.phone;
    final email = support?.email;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: const Text(
          '24/7 HELPLINE & SUPPORT',
          style: TextStyle(
            fontFamily: 'Rajdhani',
            fontWeight: FontWeight.w800,
            fontSize: 18,
            letterSpacing: 1.1,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Banner
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.primary.withOpacity(0.4)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.support_agent, color: AppColors.primary, size: 36),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'NEED ASSISTANCE?',
                        style: TextStyle(
                          fontFamily: 'Rajdhani',
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Our customer support team is active 24/7 to resolve deposit, match room, or withdrawal queries.',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Action Buttons
          if (whatsappNumber != null) ...[
            _buildSupportChannelCard(
              title: 'WhatsApp Official Chat',
              subtitle: whatsappNumber,
              icon: Icons.chat_bubble_outline,
              iconColor: const Color(0xFF25D366),
              buttonLabel: 'Chat Now',
              onTap: () => _launch('https://wa.me/${whatsappNumber.replaceAll(RegExp(r"[^0-9]"), "")}'),
            ),
            const SizedBox(height: 12),
          ],

          if (telegramLink != null) ...[
            _buildSupportChannelCard(
              title: 'Telegram Community & Alerts',
              subtitle: telegramLink,
              icon: Icons.send_rounded,
              iconColor: const Color(0xFF0088CC),
              buttonLabel: 'Join Channel',
              onTap: () => _launch(telegramLink),
            ),
            const SizedBox(height: 12),
          ],

          if (hotlinePhone != null) ...[
            _buildSupportChannelCard(
              title: 'Direct Phone Hotline',
              subtitle: hotlinePhone,
              icon: Icons.call,
              iconColor: AppColors.secondary,
              buttonLabel: 'Call Now',
              onTap: () => _launch('tel:$hotlinePhone'),
            ),
            const SizedBox(height: 12),
          ],

          if (email != null) ...[
            _buildSupportChannelCard(
              title: 'Email Support',
              subtitle: email,
              icon: Icons.email_outlined,
              iconColor: AppColors.gold,
              buttonLabel: 'Send Mail',
              onTap: () => _launch('mailto:$email'),
            ),
          ],

          if (profileP.isLoading && support == null)
            const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator(color: AppColors.primary)))
          else if (whatsappNumber == null && telegramLink == null && hotlinePhone == null && email == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'Support channels are currently being configured.',
                style: TextStyle(color: AppColors.textMuted, fontSize: 13),
              ),
            ),

          const SizedBox(height: 28),

          // FAQs
          const Text(
            'FREQUENTLY ASKED QUESTIONS',
            style: TextStyle(
              fontFamily: 'Rajdhani',
              fontWeight: FontWeight.w700,
              fontSize: 14,
              color: AppColors.textMuted,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 12),

          _buildFaqItem(
            'How do I receive Room ID & Password?',
            'Room details appear on the Match Details screen 15 minutes before match start. You also receive an in-app mobile push notification.',
          ),
          _buildFaqItem(
            'How long does a deposit take to verify?',
            'Automated and manual reviews are usually confirmed within 5 to 15 minutes after entering the correct TrxID.',
          ),
          _buildFaqItem(
            'How are tournament prizes paid?',
            'Winning rewards and per-kill bonuses are automatically credited to your in-app wallet upon match completion by the moderator.',
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildSupportChannelCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required String buttonLabel,
    required VoidCallback onTap,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 14)),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton(
            onPressed: onTap,
            style: ElevatedButton.styleFrom(
              backgroundColor: iconColor.withOpacity(0.2),
              foregroundColor: iconColor,
              elevation: 0,
              minimumSize: const Size(0, 36),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(color: iconColor.withOpacity(0.5)),
              ),
            ),
            child: Text(buttonLabel, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildFaqItem(String question, String answer) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border.withOpacity(0.3)),
      ),
      child: ExpansionTile(
        title: Text(question, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
        iconColor: AppColors.primary,
        collapsedIconColor: AppColors.textMuted,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Text(answer, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.4)),
          ),
        ],
      ),
    );
  }
}
