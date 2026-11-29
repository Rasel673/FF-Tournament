import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/tournament_model.dart';
import '../../../providers/history_provider.dart';
import '../../../providers/tournament_provider.dart';

class PlayerHistoryScreen extends StatefulWidget {
  final bool showJoinedAlert;

  const PlayerHistoryScreen({super.key, this.showJoinedAlert = false});

  @override
  State<PlayerHistoryScreen> createState() => _PlayerHistoryScreenState();
}

class _PlayerHistoryScreenState extends State<PlayerHistoryScreen> {
  int _selectedFilterIndex = 0; // 0: All, 1: Upcoming, 2: Completed
  bool _showAlert = false;

  @override
  void initState() {
    super.initState();
    _showAlert = widget.showJoinedAlert;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HistoryProvider>().fetchHistory();
      context.read<TournamentProvider>().fetchTournaments();
    });
  }

  @override
  Widget build(BuildContext context) {
    final historyP = context.watch<HistoryProvider>();
    final tournP = context.watch<TournamentProvider>();

    // Prefer real user joined matches from HistoryProvider (/api/player-history), then open/joinable matches
    final historyUpcoming = historyP.playerMatches.where((t) => !t.isCompleted).toList();
    final joinedTournaments = historyUpcoming.isNotEmpty
        ? historyUpcoming
        : tournP.tournaments.where((t) => t.isJoined && !t.isCompleted).toList();
    final activeFeatureCandidates = tournP.tournaments.where((t) => t.canJoin && !t.isCompleted).toList();
    final upcomingOrFeatured = joinedTournaments.isNotEmpty
        ? joinedTournaments
        : (activeFeatureCandidates.isNotEmpty
            ? activeFeatureCandidates.take(1).toList()
            : tournP.tournaments.where((t) => !t.isCompleted).take(1).toList());

    final completedFromHistory = historyP.playerMatches.where((t) => t.isCompleted).toList();
    final completedTournaments = completedFromHistory.isNotEmpty
        ? completedFromHistory
        : tournP.tournaments.where((t) => t.isCompleted).toList();

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        backgroundColor: AppColors.darkBackground,
        elevation: 0,
        leading: Navigator.canPop(context)
            ? IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => context.pop(),
              )
            : null,
        title: const Text(
          'My Matches',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          backgroundColor: AppColors.darkSurface,
          onRefresh: () async {
            await Future.wait([
              context.read<HistoryProvider>().fetchHistory(),
              context.read<TournamentProvider>().fetchTournaments(),
            ]);
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Success Banner (Match joined successfully)
                if (_showAlert) ...[
                  Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F291E),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFF10B981), width: 1.2),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(2),
                          decoration: const BoxDecoration(
                            color: Color(0xFF10B981),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.check, color: Colors.black, size: 14),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'Match joined successfully',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => setState(() => _showAlert = false),
                          child: const Icon(Icons.close, color: Colors.white54, size: 18),
                        ),
                      ],
                    ),
                  ),
                ],

                // 2. Filter Tabs: [ All Matches ] [ Upcoming ] [ Completed ]
                Row(
                  children: [
                    _buildPillTab(0, 'All Matches'),
                    const SizedBox(width: 8),
                    _buildPillTab(1, 'Upcoming'),
                    const SizedBox(width: 8),
                    _buildPillTab(2, 'Completed'),
                  ],
                ),
                const SizedBox(height: 20),

                // 3. Section: Newly Joined / Featured Upcoming (Portrait Card from Image 1)
                if (_selectedFilterIndex != 2) ...[
                  _buildSectionHeader(joinedTournaments.isNotEmpty ? 'Newly Joined' : 'Featured Match'),
                  const SizedBox(height: 12),
                  if (tournP.isLoading && upcomingOrFeatured.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: CircularProgressIndicator(color: AppColors.primary),
                      ),
                    )
                  else if (upcomingOrFeatured.isNotEmpty)
                    ...upcomingOrFeatured.map((t) => _buildNewlyJoinedCard(t))
                  else
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Text(
                        'You have not joined any upcoming matches yet.',
                        style: TextStyle(color: AppColors.darkTextSecondary, fontSize: 13),
                      ),
                    ),
                  const SizedBox(height: 24),
                ],

                // 4. Section: Match History (Completed Cards with DB Thumbnails from Image 1)
                if (_selectedFilterIndex != 1) ...[
                  _buildSectionHeader('Match History'),
                  const SizedBox(height: 12),
                  if (tournP.isLoading && completedTournaments.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: CircularProgressIndicator(color: AppColors.primary),
                      ),
                    )
                  else if (completedTournaments.isNotEmpty)
                    ...completedTournaments.map((t) => _buildHistoryCard(t))
                  else
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Text(
                        'No completed matches found yet.',
                        style: TextStyle(color: AppColors.darkTextSecondary, fontSize: 13),
                      ),
                    ),
                  const SizedBox(height: 24),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPillTab(int index, String label) {
    final isSelected = _selectedFilterIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilterIndex = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.darkCard,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? AppColors.primary : const Color(0xFF232D42),
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.darkTextSecondary,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.primary,
            fontSize: 16,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          height: 1,
          color: AppColors.primary.withOpacity(0.4),
        ),
      ],
    );
  }

  Widget _buildNewlyJoinedCard(TournamentModel t) {
    final portraitUrl = t.bannerImageUrl ?? t.imageUrl ?? t.categoryImageUrl;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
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
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left Vertical Portrait Image loaded from DB via API (Image 1)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 96,
                  height: 166,
                  color: const Color(0xFF161E2E),
                  child: (portraitUrl != null && portraitUrl.isNotEmpty)
                      ? Image.network(
                          portraitUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.sports_esports_rounded,
                            color: AppColors.primary,
                            size: 34,
                          ),
                        )
                      : const Icon(Icons.sports_esports_rounded, color: AppColors.primary, size: 34),
                ),
              ),
              const SizedBox(width: 12),

              // Right Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            t.title.toUpperCase(),
                            style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: t.isJoined
                                ? const Color(0xFF10B981).withOpacity(0.15)
                                : (t.canJoin ? AppColors.primary.withOpacity(0.15) : const Color(0xFF334155)),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: t.isJoined
                                  ? const Color(0xFF10B981)
                                  : (t.canJoin ? AppColors.primary : const Color(0xFF475569)),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                t.isJoined
                                    ? Icons.check
                                    : (t.canJoin ? Icons.bolt : Icons.schedule_rounded),
                                color: t.isJoined
                                    ? const Color(0xFF10B981)
                                    : (t.canJoin ? AppColors.primary : Colors.white70),
                                size: 11,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                t.isJoined ? 'Joined' : (t.canJoin ? 'Open' : 'Upcoming'),
                                style: TextStyle(
                                  color: t.isJoined
                                      ? const Color(0xFF10B981)
                                      : (t.canJoin ? AppColors.primary : Colors.white70),
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Match ${t.matchNumber}',
                      style: const TextStyle(color: AppColors.darkTextSecondary, fontSize: 11),
                    ),
                    const SizedBox(height: 8),

                    // Badges
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        _buildTag('📖 ${t.map}'),
                        _buildTag('👥 ${t.type}'),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Stat boxes: Prize, Per Kill, Entry
                    Row(
                      children: [
                        Expanded(child: _buildBoxStat('🏆', 'PRIZE', '${t.prize} BDT')),
                        const SizedBox(width: 6),
                        Expanded(child: _buildBoxStat('⚡', 'KILL', '${t.perKill} BDT')),
                        const SizedBox(width: 6),
                        Expanded(child: _buildBoxStat('🎫', 'ENTRY', '${t.entryFee} BDT')),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Starts in countdown
                    Row(
                      children: [
                        const Icon(Icons.access_time_rounded, color: AppColors.primary, size: 14),
                        const SizedBox(width: 5),
                        Text(
                          t.startsInFormatted.isNotEmpty
                              ? 'Starts in ${t.startsInFormatted}'
                              : 'Ready to play',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Room ID & Password Box
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF0C1019),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.primary.withOpacity(0.5)),
            ),
            child: Row(
              children: [
                Icon(
                  (t.roomId != null && t.roomId!.isNotEmpty)
                      ? Icons.lock_open_rounded
                      : Icons.lock_rounded,
                  color: AppColors.primary,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Room ID & Password',
                        style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        (t.roomId != null && t.roomId!.isNotEmpty)
                            ? 'ID: ${t.roomId}  •  Pass: ${t.roomPassword ?? ""}'
                            : 'Available before match starts',
                        style: const TextStyle(color: AppColors.darkTextSecondary, fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // View Match Details Button
          SizedBox(
            width: double.infinity,
            height: 40,
            child: OutlinedButton(
              onPressed: () => context.push('/matches/${t.id}'),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.primary, width: 1.2),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.visibility_rounded, color: AppColors.primary, size: 16),
                  SizedBox(width: 6),
                  Text('View Match Details', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 13)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryCard(TournamentModel t) {
    final thumbUrl = t.imageUrl ?? t.categoryImageUrl;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.darkCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary, width: 1.2),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Square Character Thumbnail from DB via API (Image 1)
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  width: 72,
                  height: 72,
                  color: const Color(0xFF161E2E),
                  child: (thumbUrl != null && thumbUrl.isNotEmpty)
                      ? Image.network(
                          thumbUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.sports_esports_rounded,
                            color: AppColors.primary,
                            size: 28,
                          ),
                        )
                      : const Icon(Icons.sports_esports_rounded, color: AppColors.primary, size: 28),
                ),
              ),
              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            t.title.toUpperCase(),
                            style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFF334155),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text('Completed', style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${t.matchNumber} • ${t.startTimeFormatted ?? "Completed"}',
                      style: const TextStyle(color: AppColors.darkTextSecondary, fontSize: 11),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _buildTag('📖 ${t.map}'),
                        const SizedBox(width: 6),
                        _buildTag('👤 ${t.type}'),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '🏆 Prize: ${t.prize} BDT • Entry: ${t.entryFee} BDT • Per Kill: ${t.perKill} BDT',
                      style: const TextStyle(color: Colors.white70, fontSize: 11),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: Color(0xFF1E293B), height: 1),
          const SizedBox(height: 10),
          if (t.position == null && t.results.isNotEmpty) ...[
            Builder(
              builder: (_) {
                final sorted = [...t.results]
                  ..sort((a, b) => (a.position ?? 9999).compareTo(b.position ?? 9999));
                final top = sorted.first;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      const Text('👑', style: TextStyle(fontSize: 13)),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Winner: ${top.playerName ?? "Player"} (${top.kills} Kills • ${top.prize} BDT)',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.accentGold,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildMiniStat('⭐', 'RANK', t.position != null ? '#${t.position}' : '—'),
              _buildMiniStat('💀', 'KILLS', t.playerKills != null ? '${t.playerKills}' : '—'),
              _buildMiniStat('💼', 'WINNINGS', t.playerPrize != null ? '${t.playerPrize!.toInt()} BDT' : '—'),
              SizedBox(
                height: 32,
                child: OutlinedButton(
                  onPressed: () => context.push('/matches/${t.id}'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    side: const BorderSide(color: AppColors.primary, width: 1),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.visibility_rounded, color: AppColors.primary, size: 14),
                      SizedBox(width: 4),
                      Text('View Details', style: TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFF141A28),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFF26334D)),
      ),
      child: Text(text, style: const TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.w600)),
    );
  }

  Widget _buildBoxStat(String icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
      decoration: BoxDecoration(
        color: const Color(0xFF0F1522),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF1F293D)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(icon, style: const TextStyle(fontSize: 10)),
              const SizedBox(width: 3),
              Text(label, style: const TextStyle(color: AppColors.darkTextSecondary, fontSize: 8, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildMiniStat(String icon, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(icon, style: const TextStyle(fontSize: 10)),
            const SizedBox(width: 3),
            Text(label, style: const TextStyle(color: AppColors.darkTextMuted, fontSize: 9)),
          ],
        ),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
