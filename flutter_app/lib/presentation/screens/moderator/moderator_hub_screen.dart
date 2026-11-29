import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/moderator_provider.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/match_card.dart';

class ModeratorHubScreen extends StatefulWidget {
  const ModeratorHubScreen({super.key});

  @override
  State<ModeratorHubScreen> createState() => _ModeratorHubScreenState();
}

class _ModeratorHubScreenState extends State<ModeratorHubScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final modP = context.read<ModeratorProvider>();
    final authUser = context.read<AuthProvider>().user;
    await modP.fetchStatus();
    if (!mounted) return;
    final isMod = modP.status?.isModerator == true || (authUser?.isModerator ?? false) || (authUser?.isAdmin ?? false);
    if (isMod) {
      await Future.wait([
        modP.fetchModeratorTournaments(),
        modP.fetchEarnings(),
      ]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final modP = context.watch<ModeratorProvider>();
    final user = context.watch<AuthProvider>().user;
    final status = modP.status;

    final isMod = status?.isModerator == true || (user != null && (user.isModerator || user.isAdmin));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: const Text(
          'MODERATOR HUB',
          style: TextStyle(
            fontFamily: 'Rajdhani',
            fontWeight: FontWeight.w800,
            fontSize: 20,
            letterSpacing: 1.2,
          ),
        ),
      ),
      body: modP.isLoading && status == null
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : RefreshIndicator(
              color: AppColors.primary,
              backgroundColor: AppColors.surface,
              onRefresh: _loadData,
              child: isMod ? _buildModeratorDashboard(context, modP) : _buildEligibilitySection(context, status),
            ),
    );
  }

  // View for players applying or checking eligibility (Minimum 5 matches played requirement)
  Widget _buildEligibilitySection(BuildContext context, dynamic status) {
    final played = status?.tournamentsPlayed ?? 0;
    final requiredMatches = status?.minTournamentsRequired ?? 5;
    final canApply = status?.canApply ?? (played >= requiredMatches);
    final application = status?.latestApplication;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Hero Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.primary.withOpacity(0.4)),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.shield, color: AppColors.primary, size: 48),
              ),
              const SizedBox(height: 16),
              const Text(
                'BECOME A TOURNAMENT MODERATOR',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Rajdhani',
                  fontWeight: FontWeight.w800,
                  fontSize: 20,
                  color: Colors.white,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Host tournaments, manage rooms, verify match results, and earn 10% commission on every tournament entry pool!',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.4),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Eligibility Check Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border.withOpacity(0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'ELIGIBILITY REQUIREMENT',
                style: TextStyle(
                  fontFamily: 'Rajdhani',
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: AppColors.primary,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Tournaments Played Requirement:', style: TextStyle(color: Colors.white, fontSize: 13)),
                  Text('$played / $requiredMatches Matches',
                      style: TextStyle(
                        fontFamily: 'Rajdhani',
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: played >= requiredMatches ? AppColors.success : AppColors.gold,
                      )),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: (played / requiredMatches).clamp(0.0, 1.0),
                  backgroundColor: AppColors.surfaceLight,
                  color: played >= requiredMatches ? AppColors.success : AppColors.gold,
                  minHeight: 10,
                ),
              ),
              const SizedBox(height: 12),
              if (played < requiredMatches) ...[
                Text(
                  '⚠️ You must play at least $requiredMatches tournaments before you can apply to become a moderator (or be appointed directly by the admin).',
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
              ] else ...[
                const Row(
                  children: [
                    Icon(Icons.check_circle, color: AppColors.success, size: 16),
                    SizedBox(width: 6),
                    Text('You have fulfilled the match requirement!',
                        style: TextStyle(color: AppColors.success, fontSize: 12, fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Existing Application Status (if any)
        if (application != null) ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.gold.withOpacity(0.4)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('APPLICATION STATUS',
                        style: TextStyle(fontFamily: 'Rajdhani', fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.gold)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.gold.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        application.status.toUpperCase(),
                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.gold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  application.adminNote != null && application.adminNote!.isNotEmpty
                      ? 'Admin Note: ${application.adminNote}'
                      : 'Your application is currently under review by platform admins. You will receive a notification once decided.',
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],

        // Action Button
        ElevatedButton.icon(
          onPressed: canApply ? () => context.push('/moderator/apply') : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            disabledBackgroundColor: AppColors.surfaceLight,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          icon: const Icon(Icons.assignment_turned_in, color: Colors.white),
          label: Text(
            application != null ? 'RE-SUBMIT APPLICATION' : 'APPLY FOR MODERATOR ROLE',
            style: const TextStyle(fontFamily: 'Rajdhani', fontWeight: FontWeight.w800, fontSize: 16, color: Colors.white),
          ),
        ),
      ],
    );
  }

  // Dashboard for verified moderators
  Widget _buildModeratorDashboard(BuildContext context, ModeratorProvider modP) {
    final earnings = modP.earnings;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Commission Balance Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.primary.withOpacity(0.4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'MODERATOR COMMISSION WALLET (10%)',
                    style: TextStyle(
                      fontFamily: 'Rajdhani',
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                      color: AppColors.primary,
                      letterSpacing: 1.1,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text('ACTIVE MOD', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.secondary)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                Formatters.currency(earnings?.availableBalance ?? 0),
                style: const TextStyle(
                  fontFamily: 'Rajdhani',
                  fontWeight: FontWeight.w800,
                  fontSize: 28,
                  color: AppColors.gold,
                ),
              ),
              if (earnings != null && earnings.walletBalance != earnings.moderatorBalance) ...[
                const SizedBox(height: 4),
                Text(
                  'Wallet limit: ${Formatters.currency(earnings.walletBalance)} • Pool: ${Formatters.currency(earnings.moderatorBalance)}',
                  style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                ),
              ],
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total Earned: ${Formatters.currency(earnings?.totalEarned ?? 0)}',
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                  TextButton.icon(
                    onPressed: () => context.push('/moderator/earnings'),
                    style: TextButton.styleFrom(foregroundColor: AppColors.primary, padding: EdgeInsets.zero),
                    icon: const Icon(Icons.account_balance, size: 16),
                    label: const Text('Cashout & History', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Quick Actions Grid
        const Text(
          'MODERATOR ACTIONS',
          style: TextStyle(
            fontFamily: 'Rajdhani',
            fontWeight: FontWeight.w700,
            fontSize: 14,
            color: Colors.white,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: _buildActionTile(
                icon: Icons.add_circle_outline,
                title: 'Arrange Match',
                subtitle: 'Create tournament',
                color: AppColors.primary,
                onTap: () => context.push('/moderator/create-match'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionTile(
                icon: Icons.vpn_key_outlined,
                title: 'Update Room',
                subtitle: 'ID & Password',
                color: AppColors.secondary,
                onTap: () => context.push('/moderator/update-room'),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: _buildActionTile(
                icon: Icons.emoji_events_outlined,
                title: 'Submit Results',
                subtitle: 'Scores & Payouts',
                color: AppColors.gold,
                onTap: () => context.push('/moderator/submit-results'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionTile(
                icon: Icons.payments_outlined,
                title: 'Withdraw Share',
                subtitle: 'Mod Payout Request',
                color: AppColors.accentCyan,
                onTap: () => context.push('/moderator/earnings'),
              ),
            ),
          ],
        ),

        const SizedBox(height: 24),

        // Assigned / Created Tournaments
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'MANAGED TOURNAMENTS',
              style: TextStyle(
                fontFamily: 'Rajdhani',
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: Colors.white,
                letterSpacing: 1.1,
              ),
            ),
            Text(
              '${modP.moderatorTournaments.length} Matches',
              style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          ],
        ),

        const SizedBox(height: 12),

        if (modP.moderatorTournaments.isEmpty)
          EmptyStateView(
            icon: Icons.sports_esports_outlined,
            title: 'No Matches Assigned',
            message: 'You have not arranged any tournaments yet. Tap "Arrange Match" above to schedule one!',
            buttonText: 'Arrange Match',
            onButtonPressed: () => context.push('/moderator/create-match'),
          )
        else
          ...modP.moderatorTournaments.map((t) {
            final isDone = t.isCompleted;
            final isPending = t.status == 'pending_approval';
            final hasRoom = t.roomId != null && t.roomId!.isNotEmpty;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                MatchCard(
                  tournament: t,
                  bottomMargin: isDone ? 16 : 8,
                  onTap: () => context.push('/matches/${t.id}'),
                  onJoin: () => isDone
                      ? context.push('/matches/${t.id}')
                      : context.push('/moderator/update-room?id=${t.id}'),
                  actionLabel: isDone
                      ? 'View Results'
                      : (hasRoom ? 'Edit Room ID' : 'Set Room ID'),
                  actionColor: isDone ? const Color(0xFF334155) : AppColors.primary,
                ),
                if (!isDone)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: OutlinedButton.icon(
                      onPressed: () => context.push('/moderator/submit-results?id=${t.id}'),
                      icon: Icon(
                        isPending ? Icons.edit_note_rounded : Icons.emoji_events_outlined,
                        size: 18,
                      ),
                      label: Text(
                        isPending
                            ? 'PENDING ADMIN APPROVAL — EDIT RESULTS'
                            : 'SUBMIT MATCH RESULTS (${t.slotsFilled} JOINED)',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: isPending ? AppColors.secondary : AppColors.gold,
                        side: BorderSide(
                          color: (isPending ? AppColors.secondary : AppColors.gold).withOpacity(0.5),
                        ),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
              ],
            );
          }),
      ],
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 14)),
            const SizedBox(height: 2),
            Text(subtitle, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}
