import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/snackbar_utils.dart';
import '../../../data/models/result_model.dart';
import '../../../data/models/tournament_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/history_provider.dart';
import '../../../providers/home_provider.dart';
import '../../../providers/tournament_provider.dart';
import '../../../providers/wallet_provider.dart';
import '../../widgets/prize_pool_sheet.dart';

class MatchDetailScreen extends StatefulWidget {
  final int tournamentId;

  const MatchDetailScreen({super.key, required this.tournamentId});

  @override
  State<MatchDetailScreen> createState() => _MatchDetailScreenState();
}

class _MatchDetailScreenState extends State<MatchDetailScreen> {
  Timer? _countdownTimer;
  Duration _remaining = Duration.zero;
  int? _syncedTournamentId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future.wait([
        context.read<TournamentProvider>().fetchTournamentDetail(widget.tournamentId),
        context.read<WalletProvider>().fetchWallet(),
      ]);
      _syncFromSelected();
    });
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && _remaining.inSeconds > 0) {
        setState(() => _remaining = _remaining - const Duration(seconds: 1));
      }
    });
  }

  void _syncFromSelected() {
    final t = context.read<TournamentProvider>().selectedTournament;
    if (t == null) return;
    _syncedTournamentId = t.id;
    if (t.startsInSeconds > 0) {
      setState(() => _remaining = Duration(seconds: t.startsInSeconds));
    } else if (t.startTime != null && t.startTime!.isAfter(DateTime.now())) {
      setState(() => _remaining = t.startTime!.difference(DateTime.now()));
    } else {
      setState(() => _remaining = Duration.zero);
    }
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _copyToClipboard(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    SnackbarUtils.showSuccess(context, '$label copied to clipboard!');
  }

  Future<void> _openTutorialVideo(String? videoUrl) async {
    if (videoUrl == null || videoUrl.trim().isEmpty) {
      SnackbarUtils.showInfo(context, 'No tutorial video configured for this match yet.');
      return;
    }
    final uri = Uri.tryParse(videoUrl.trim());
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        SnackbarUtils.showError(context, 'Could not open tutorial video link.');
      }
    }
  }

  Future<void> _confirmJoin(TournamentModel tournament) async {
    if (!tournament.canJoin && !tournament.isJoined) {
      SnackbarUtils.showError(
        context,
        tournament.status == 'upcoming'
            ? 'This match is upcoming and not open for registration yet.'
            : 'This match is closed for joining.',
      );
      return;
    }

    final wallet = context.read<WalletProvider>();
    final auth = context.read<AuthProvider>();
    await wallet.fetchWallet();
    if (!mounted) return;

    final balance = wallet.wallet != null ? wallet.balance : (auth.user?.balance ?? 0);

    if (balance < tournament.entryFee) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: AppColors.darkCard,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.primary, width: 1.2),
          ),
          title: const Text('Insufficient Balance', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          content: Text(
            'You need ${tournament.entryFee} BDT to join, but your current balance is $balance BDT. Would you like to deposit money now?',
            style: const TextStyle(color: AppColors.darkTextSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel', style: TextStyle(color: AppColors.darkTextMuted)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                context.push('/wallet/deposit');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                minimumSize: const Size(0, 40),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Deposit Now'),
            ),
          ],
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.darkCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.primary, width: 1.2),
        ),
        title: const Text('Confirm Match Entry', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tournament: ${tournament.title}', style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 8),
            Text('Entry Fee: ${tournament.entryFee} BDT',
                style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Remaining Balance: ${balance - tournament.entryFee} BDT',
                style: const TextStyle(color: AppColors.darkTextSecondary)),
            const SizedBox(height: 12),
            const Text(
              '⚠️ Room details will appear on this screen before the match starts.',
              style: TextStyle(color: AppColors.accentGold, fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AppColors.darkTextMuted)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final success = await context.read<TournamentProvider>().joinTournament(tournament.id);
              if (mounted) {
                if (success) {
                  await Future.wait([
                    context.read<WalletProvider>().fetchWallet(),
                    context.read<HomeProvider>().fetchHomeData(),
                    context.read<HistoryProvider>().fetchHistory(),
                  ]);
                  if (mounted) {
                    SnackbarUtils.showSuccess(context, 'Match joined successfully!');
                    context.push('/history', extra: {'joined': true});
                  }
                } else {
                  final err = context.read<TournamentProvider>().errorMessage;
                  SnackbarUtils.showError(context, err ?? 'Failed to join tournament.');
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              minimumSize: const Size(0, 40),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Confirm & Pay'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tournP = context.watch<TournamentProvider>();
    final authUser = context.watch<AuthProvider>().user;
    final tournament = tournP.selectedTournament;

    if (tournament != null && _syncedTournamentId != tournament.id) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _syncFromSelected());
    }

    if (tournP.isLoading || tournament == null) {
      return Scaffold(
        backgroundColor: AppColors.darkBackground,
        appBar: AppBar(
          backgroundColor: AppColors.darkBackground,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => context.pop(),
          ),
          title: const Text('Join the Battle', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
        body: const Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }

    final availableSpots = tournament.playersNeeded;
    final hours = _remaining.inHours;
    final mins = _remaining.inMinutes.remainder(60);
    final secs = _remaining.inSeconds.remainder(60);

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        backgroundColor: AppColors.darkBackground,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.pop(),
        ),
        title: Text(
          tournament.isCompleted ? 'Match Results' : 'Join the Battle',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primary,
                backgroundColor: AppColors.darkSurface,
                onRefresh: () async {
                  await context.read<TournamentProvider>().fetchTournamentDetail(widget.tournamentId);
                  _syncFromSelected();
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Top Match Summary Card
                      _buildTopSummaryCard(tournament),
                      const SizedBox(height: 20),

                      // Room ID & Pass (If Joined)
                      if (tournament.isJoined) ...[
                        _buildRoomDetailsCard(tournament),
                        const SizedBox(height: 20),
                      ],

                      // Completed Match Winners & Results (Shown when ended or results published)
                      if (tournament.isCompleted || tournament.results.isNotEmpty) ...[
                        _buildMatchResultsSection(tournament, authUser?.uid),
                        const SizedBox(height: 20),
                      ],

                      // 2. Rules & Regulations Section Header
                      const Row(
                        children: [
                          Icon(Icons.rule_rounded, color: AppColors.primary, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'RULES & REGULATIONS',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // 3. Tutorial Video Banner with DB Background Image
                      _buildTutorialVideoCard(tournament),
                      const SizedBox(height: 16),

                      // 4. Subsection: Dynamic Rules Title from Database API
                      Row(
                        children: [
                          const Icon(Icons.sports_esports_rounded, color: AppColors.primary, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              tournament.rulesTitle.toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // 5. Dynamic Rules List from Database API
                      if (tournament.rules.isEmpty)
                        const Text(
                          'Standard fair-play tournament rules apply.',
                          style: TextStyle(color: AppColors.darkTextSecondary, fontSize: 13),
                        )
                      else
                        ...tournament.rules.asMap().entries.map((entry) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _buildRuleItem('${entry.key + 1}', entry.value),
                            )),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),

            // 6. Sticky Bottom Action Bar
            _buildBottomJoinBar(tournament, hours, mins, secs, availableSpots),
          ],
        ),
      ),
    );
  }

  Widget _buildTopSummaryCard(TournamentModel tournament) {
    final heroUrl = tournament.bannerImageUrl ?? tournament.imageUrl ?? tournament.categoryImageUrl;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.darkCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.12),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          if (heroUrl != null && heroUrl.isNotEmpty)
            Positioned.fill(
              child: Opacity(
                opacity: 0.24,
                child: Image.network(
                  heroUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
            ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.darkCard.withOpacity(0.85),
                  AppColors.darkCard.withOpacity(0.65),
                ],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildTopStat('🏆', 'WINNING PRIZE', '${tournament.prize} BDT'),
                    _buildTopStat('⚡', 'PER KILL', '${tournament.perKill} BDT'),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildTopStat('🎫', 'ENTRY FEE', '${tournament.entryFee} BDT'),
                    GestureDetector(
                      onTap: () => PrizePoolSheet.show(context, tournament),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.darkSurface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.primary, width: 1.2),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.visibility_rounded, color: AppColors.primary, size: 16),
                            SizedBox(width: 6),
                            Text(
                              'PRIZE POOL',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopStat(String icon, String label, String value) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(icon, style: const TextStyle(fontSize: 18)),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: AppColors.darkTextSecondary,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTutorialVideoCard(TournamentModel tournament) {
    final thumbUrl = tournament.tutorialImageUrl ?? tournament.bannerImageUrl ?? tournament.imageUrl;

    return GestureDetector(
      onTap: () => _openTutorialVideo(tournament.tutorialVideoUrl),
      child: Container(
        height: 130,
        decoration: BoxDecoration(
          color: const Color(0xFF161F2E),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.primary.withOpacity(0.5)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (thumbUrl != null && thumbUrl.isNotEmpty)
              Image.network(
                thumbUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            Container(
              color: Colors.black.withOpacity(0.45),
            ),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.65),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.white30),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.play_circle_filled_rounded, color: Colors.white, size: 26),
                    SizedBox(width: 8),
                    Text(
                      'WATCH TUTORIAL VIDEO',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRuleItem(String number, String text) {
    final cleanedText = text.replaceFirst(RegExp(r'^\s*\d+[\.\)]\s*'), '');

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.primary, width: 1.2),
          ),
          alignment: Alignment.center,
          child: Text(
            number,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            cleanedText,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRoomDetailsCard(TournamentModel t) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF141F16),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.success, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.lock_open_rounded, color: AppColors.success, size: 18),
              SizedBox(width: 8),
              Text(
                'ROOM CREDENTIALS',
                style: TextStyle(color: AppColors.success, fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (t.roomId != null && t.roomId!.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Room ID: ${t.roomId}', style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
                IconButton(
                  icon: const Icon(Icons.copy, color: AppColors.success, size: 18),
                  onPressed: () => _copyToClipboard(t.roomId!, 'Room ID'),
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Password: ${t.roomPassword ?? ""}', style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
                IconButton(
                  icon: const Icon(Icons.copy, color: AppColors.success, size: 18),
                  onPressed: () => _copyToClipboard(t.roomPassword ?? '', 'Password'),
                ),
              ],
            ),
          ] else ...[
            const Text(
              'Room ID & Password will be revealed 15 minutes before match start.',
              style: TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }

  String _positionLabel(int? pos, List<PrizeDistributionItem> tiers) {
    if (pos == null || pos <= 0) return 'Participant';
    if (pos == 1) return '1st Prize (Winner)';
    if (pos == 2) return '2nd Prize';
    if (pos == 3) return '3rd Prize';
    if (pos - 1 < tiers.length && tiers[pos - 1].position.isNotEmpty) {
      return tiers[pos - 1].position;
    }
    return '${pos}th Prize';
  }

  void _openProofViewer(String imageUrl) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.darkBackground,
        insetPadding: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Scoreboard Proof',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white70),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
            ),
            Flexible(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
                child: InteractiveViewer(
                  child: Image.network(imageUrl, fit: BoxFit.contain),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMatchResultsSection(TournamentModel tournament, String? currentUserUid) {
    final sortedResults = List<ResultModel>.from(tournament.results)
      ..sort((a, b) => (a.position ?? 9999).compareTo(b.position ?? 9999));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Row(
              children: [
                Icon(Icons.emoji_events_rounded, color: AppColors.accentGold, size: 20),
                SizedBox(width: 8),
                Text(
                  'MATCH WINNERS & RESULTS',
                  style: TextStyle(
                    color: AppColors.accentGold,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppColors.accentGold.withOpacity(0.4)),
              ),
              child: Text(
                sortedResults.isNotEmpty ? 'ENDED • VERIFIED' : 'ENDED',
                style: const TextStyle(
                  color: AppColors.accentGold,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        if (sortedResults.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.darkCard,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF1E293B)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.hourglass_top_rounded, color: AppColors.primary, size: 18),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Official winner results are pending moderator verification.',
                        style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                if (tournament.prizePoolDistribution.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Divider(color: Color(0xFF1E293B), height: 1),
                  const SizedBox(height: 10),
                  const Text(
                    'PRIZE BREAKDOWN',
                    style: TextStyle(color: AppColors.darkTextMuted, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ...tournament.prizePoolDistribution.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final item = entry.value;
                    final icons = ['👑', '🥈', '🥉', '🏅'];
                    final iconStr = idx < icons.length ? icons[idx] : '🎖';
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '$iconStr ${item.position}',
                            style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                          Text(
                            item.prizeFormatted,
                            style: const TextStyle(color: AppColors.accentGold, fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ],
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.darkCard,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.accentGold.withOpacity(0.45), width: 1.2),
            ),
            child: Column(
              children: sortedResults.asMap().entries.map((entry) {
                final idx = entry.key;
                final res = entry.value;
                final pos = res.position ?? (idx + 1);
                final isFirst = pos == 1;
                final isMe = currentUserUid != null && res.playerUid == currentUserUid;
                final medals = ['👑', '🥈', '🥉', '🏅'];
                final medal = (pos >= 1 && pos <= medals.length) ? medals[pos - 1] : '🎖';
                final rankColor = pos == 1
                    ? AppColors.accentGold
                    : (pos == 2
                        ? const Color(0xFFCBD5E1)
                        : (pos == 3 ? const Color(0xFFD97706) : AppColors.darkTextSecondary));

                return Container(
                  margin: EdgeInsets.only(bottom: idx == sortedResults.length - 1 ? 0 : 10),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: isFirst ? AppColors.accentGold.withOpacity(0.08) : const Color(0xFF0F172A),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isFirst
                          ? AppColors.accentGold.withOpacity(0.6)
                          : (isMe ? AppColors.success.withOpacity(0.6) : const Color(0xFF1E293B)),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: rankColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        alignment: Alignment.center,
                        child: Text(medal, style: const TextStyle(fontSize: 18)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  _positionLabel(res.position, tournament.prizePoolDistribution),
                                  style: TextStyle(
                                    color: rankColor,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                if (isMe) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                    decoration: BoxDecoration(
                                      color: AppColors.success.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const Text(
                                      'YOU',
                                      style: TextStyle(color: AppColors.success, fontSize: 9, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              res.playerName ?? 'Winner Player',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'UID: ${res.playerUid ?? '—'}  •  ⚡ ${res.kills} Kills',
                              style: const TextStyle(color: AppColors.darkTextMuted, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${res.prize} BDT',
                            style: const TextStyle(
                              color: AppColors.success,
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const Text(
                            'WON',
                            style: TextStyle(
                              color: AppColors.darkTextMuted,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),

        if (tournament.resultNote != null && tournament.resultNote!.trim().isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF1E293B)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.campaign_rounded, color: AppColors.primary, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    tournament.resultNote!,
                    style: const TextStyle(color: Colors.white70, fontSize: 12, height: 1.45),
                  ),
                ),
              ],
            ),
          ),
        ],

        if (tournament.proofImage != null && tournament.proofImage!.trim().isNotEmpty) ...[
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () => _openProofViewer(tournament.proofImage!),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.darkCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF1E293B)),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 120,
                    width: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(
                          tournament.proofImage!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Center(
                            child: Text(
                              'Scoreboard proof uploaded',
                              style: TextStyle(color: AppColors.darkTextMuted, fontSize: 12),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 8,
                          bottom: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.72),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.zoom_in_rounded, color: Colors.white, size: 14),
                                SizedBox(width: 4),
                                Text(
                                  'View Scoreboard Proof',
                                  style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildBottomJoinBar(TournamentModel tournament, int hours, int mins, int secs, int availableSpots) {
    final bool isEnded = tournament.isCompleted;
    final String endedText = tournament.startTimeFormatted != null && tournament.startTimeFormatted!.isNotEmpty
        ? 'Ended • ${tournament.startTimeFormatted}'
        : 'Match Ended';
    final String participantsText = tournament.results.isNotEmpty
        ? '${tournament.slotsFilled} Joined • ${tournament.results.length} Winners'
        : '${tournament.slotsFilled} Players Joined';

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: const BoxDecoration(
        color: AppColors.darkSurface,
        border: Border(
          top: BorderSide(color: Color(0xFF1E2638), width: 1),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(
                      isEnded ? Icons.emoji_events_rounded : Icons.access_time_rounded,
                      color: isEnded ? AppColors.accentGold : AppColors.primary,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        isEnded
                            ? endedText
                            : '${hours}h : ${mins.toString().padLeft(2, '0')}m : ${secs.toString().padLeft(2, '0')}s',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: isEnded ? AppColors.accentGold : AppColors.primary,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(width: 1, height: 14, color: Colors.white24, margin: const EdgeInsets.symmetric(horizontal: 8)),
              Text(
                isEnded ? participantsText : '$availableSpots Spots available',
                style: TextStyle(
                  color: isEnded ? Colors.white70 : AppColors.primary,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: (tournament.isJoined || tournament.isCompleted) ? null : () => _confirmJoin(tournament),
              style: ElevatedButton.styleFrom(
                backgroundColor: tournament.isJoined && !tournament.isCompleted
                    ? const Color(0xFF10B981)
                    : (tournament.isCompleted
                        ? const Color(0xFF334155)
                        : (!tournament.canJoin ? const Color(0xFF475569) : AppColors.primary)),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
              child: Text(
                tournament.isCompleted
                    ? (tournament.results.isNotEmpty
                        ? 'MATCH COMPLETED • WINNERS ANNOUNCED'
                        : 'MATCH COMPLETED • RESULTS PENDING')
                    : (tournament.isJoined
                        ? 'JOINED ✓'
                        : (!tournament.canJoin ? 'OPENING SOON' : 'JOIN')),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
