import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/home_provider.dart';
import '../../../providers/profile_provider.dart';
import '../../../providers/wallet_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Log Out', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: const Text('Are you sure you want to log out of FF Tournament?', style: TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await context.read<AuthProvider>().logout();
              if (context.mounted) {
                context.read<WalletProvider>().clearWallet();
                context.go('/login');
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              minimumSize: const Size(0, 40),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authP = context.watch<AuthProvider>();
    final walletP = context.watch<WalletProvider>();
    final profileP = context.watch<ProfileProvider>();
    final homeP = context.watch<HomeProvider>();
    final user = authP.user;
    final support = profileP.support ?? homeP.support;
    final minModMatches = support?.minTournamentsForModerator ?? 5;
    final dynamicRules = support?.defaultRules ?? const [];
    final rulesDialogTitle = support?.rulesTitle ?? 'Fairplay Rules';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: const Text(
          'PROFILE & SETTINGS',
          style: TextStyle(
            fontFamily: 'Rajdhani',
            fontWeight: FontWeight.w800,
            fontSize: 20,
            letterSpacing: 1.2,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Profile Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.surface, Color(0xFF1E293B)],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.primary.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 34,
                  backgroundColor: AppColors.primary.withOpacity(0.2),
                  backgroundImage: (user?.avatar != null && user!.avatar!.isNotEmpty)
                      ? NetworkImage(user.avatar!)
                      : null,
                  child: (user?.avatar == null || user!.avatar!.isEmpty)
                      ? const Icon(Icons.person, color: AppColors.primary, size: 40)
                      : null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              user?.name ?? 'Player',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (user != null && (user.isModerator || user.isAdmin)) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.secondary.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                user.isAdmin ? 'ADMIN' : 'MODERATOR',
                                style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppColors.secondary),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user?.phone ?? '',
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                      ),
                      if (user?.gameUid != null && user!.gameUid!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          'FF UID: ${user.gameUid}',
                          style: const TextStyle(color: AppColors.gold, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
                  onPressed: () => context.push('/profile/edit'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Moderator Hub Access Tile
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primary.withOpacity(0.25),
                  AppColors.surface,
                ],
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.primary.withOpacity(0.4)),
            ),
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: AppColors.primary,
                radius: 18,
                child: Icon(Icons.shield, color: Colors.white, size: 20),
              ),
              title: const Text(
                'MODERATOR HUB',
                style: TextStyle(fontFamily: 'Rajdhani', fontWeight: FontWeight.w800, fontSize: 16, color: Colors.white),
              ),
              subtitle: Text(
                user != null && (user.isModerator || user.isAdmin)
                    ? 'Host tournaments, set rooms & earn 10% commission'
                    : 'Apply to become tournament moderator (Req: $minModMatches matches)',
                style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
              ),
              trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.primary),
              onTap: () => context.push('/moderator'),
            ),
          ),

          const SizedBox(height: 20),

          // Menu Options
          _buildMenuSection(
            'ACCOUNT & GAMING',
            [
              _buildMenuItem(
                icon: Icons.person_outline,
                title: 'Edit In-Game UID & Profile',
                subtitle: 'Update player name and Free Fire UID',
                onTap: () => context.push('/profile/edit'),
              ),
              _buildMenuItem(
                icon: Icons.history,
                title: 'Match History & Leaderboard',
                subtitle: 'View past tournaments and kill stats',
                onTap: () => context.push('/history'),
              ),
              _buildMenuItem(
                icon: Icons.account_balance_wallet_outlined,
                title: 'Wallet & Withdrawals',
                subtitle: 'Balance: ${Formatters.currency(walletP.balance)}',
                onTap: () => context.push('/wallet'),
              ),
            ],
          ),

          const SizedBox(height: 16),

          _buildMenuSection(
            'SUPPORT & LEGAL',
            [
              _buildMenuItem(
                icon: Icons.headset_mic_outlined,
                title: '24/7 Helpline & Support',
                subtitle: 'WhatsApp, Telegram & Call assistance',
                onTap: () => context.push('/support'),
              ),
              _buildMenuItem(
                icon: Icons.rule_outlined,
                title: 'Tournament Fairplay Rules',
                subtitle: 'Rules, anti-cheat & guidelines',
                onTap: () async {
                  if (profileP.support == null) {
                    await context.read<ProfileProvider>().fetchSupport();
                  }
                  if (!context.mounted) return;
                  final latestSupport = context.read<ProfileProvider>().support ?? support;
                  final latestTitle = latestSupport?.rulesTitle ?? rulesDialogTitle;
                  final latestRules = (latestSupport?.defaultRules.isNotEmpty ?? false)
                      ? latestSupport!.defaultRules
                      : dynamicRules;
                  final rulesBody = latestRules.isNotEmpty
                      ? latestRules
                          .asMap()
                          .entries
                          .map((e) => '${e.key + 1}. ${e.value.replaceFirst(RegExp(r'^\s*\d+[\.\)]\s*'), '')}')
                          .join('\n\n')
                      : 'Standard fair-play tournament rules apply. Always double check your in-game UID before joining.';

                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: AppColors.surface,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      title: Text(latestTitle, style: const TextStyle(color: Colors.white)),
                      content: SingleChildScrollView(
                        child: Text(
                          rulesBody,
                          style: const TextStyle(color: AppColors.textSecondary, height: 1.45),
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('I Understand', style: TextStyle(color: AppColors.primary)),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Logout Button
          OutlinedButton.icon(
            onPressed: () => _confirmLogout(context),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.danger),
              foregroundColor: AppColors.danger,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            icon: const Icon(Icons.logout),
            label: const Text('LOG OUT ACCOUNT', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.1)),
          ),

          const SizedBox(height: 20),

          // Version info
          const Center(
            child: Text(
              'FF Tournament App v1.0.0\nPowered by Antigravity Gaming Engine',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textMuted, fontSize: 11),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildMenuSection(String sectionTitle, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          sectionTitle,
          style: const TextStyle(
            fontFamily: 'Rajdhani',
            fontWeight: FontWeight.w700,
            fontSize: 13,
            color: AppColors.textMuted,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border.withOpacity(0.3)),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary, size: 22),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 13, color: AppColors.textMuted),
      onTap: onTap,
    );
  }
}
