import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/tournament_model.dart';

class PrizePoolSheet extends StatelessWidget {
  final TournamentModel tournament;

  const PrizePoolSheet({super.key, required this.tournament});

  static void show(BuildContext context, TournamentModel tournament) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => PrizePoolSheet(tournament: tournament),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalPrize = tournament.prize;
    final breakdown = tournament.prizePoolDistribution.map((d) => {
          'label': d.position,
          'amount': d.prizeFormatted,
        }).toList();

    final matchId = tournament.matchNumber.isNotEmpty
        ? tournament.matchNumber
        : 'No.${tournament.id}';

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0F1522),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        border: Border.all(color: AppColors.primary, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 48,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF64748B),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Header
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.emoji_events_rounded, color: AppColors.primary, size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tournament Prize Pool',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${tournament.title.toUpperCase()} || Match $matchId',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.darkTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: Color(0xFF1E293B),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close_rounded, color: Colors.white, size: 18),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Prize Rows
          ...breakdown.asMap().entries.map((entry) {
            final idx = entry.key;
            final item = entry.value;
            final icons = ['👑', '🥈', '🥉', '🏅'];
            final iconStr = item['icon'] ?? (idx < icons.length ? icons[idx] : '🎖');
            final posNum = idx + 1;
            final matchedList = tournament.results.where((r) => r.position == posNum).toList();
            final matchedWinner = matchedList.isNotEmpty ? matchedList.first : null;

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF141C2C),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: matchedWinner != null
                      ? AppColors.success.withOpacity(0.5)
                      : const Color(0xFF1E293B),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Text(iconStr, style: const TextStyle(fontSize: 16)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item['label'] ?? '',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              if (matchedWinner != null) ...[
                                const SizedBox(height: 2),
                                Text(
                                  'Winner: ${matchedWinner.playerName ?? 'Player'} (${matchedWinner.kills} Kills • Won ${matchedWinner.prize} BDT)',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.success,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    item['amount'] ?? '',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.accentGold,
                    ),
                  ),
                ],
              ),
            );
          }),

          const SizedBox(height: 6),
          const Divider(color: AppColors.primary, thickness: 1.0),
          const SizedBox(height: 8),

          // Total Prize Pool Row
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.primary.withOpacity(0.5)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.emoji_events, color: AppColors.primary, size: 22),
                    SizedBox(width: 8),
                    Text(
                      'Total Prize Pool',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                Text(
                  '$totalPrize Taka',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
