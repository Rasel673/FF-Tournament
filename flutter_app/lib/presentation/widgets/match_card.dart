import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/tournament_model.dart';
import 'prize_pool_sheet.dart';

class MatchCard extends StatefulWidget {
  final TournamentModel tournament;
  final VoidCallback onTap;
  final VoidCallback? onJoin;
  final String? actionLabel;
  final Color? actionColor;
  final double bottomMargin;

  const MatchCard({
    super.key,
    required this.tournament,
    required this.onTap,
    this.onJoin,
    this.actionLabel,
    this.actionColor,
    this.bottomMargin = 16,
  });

  @override
  State<MatchCard> createState() => _MatchCardState();
}

class _MatchCardState extends State<MatchCard> {
  Timer? _timer;
  late Duration _remaining;

  @override
  void initState() {
    super.initState();
    _syncRemaining();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && _remaining.inSeconds > 0) {
        setState(() => _remaining = _remaining - const Duration(seconds: 1));
      }
    });
  }

  @override
  void didUpdateWidget(covariant MatchCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tournament.id != widget.tournament.id ||
        oldWidget.tournament.startsInSeconds != widget.tournament.startsInSeconds) {
      _syncRemaining();
    }
  }

  void _syncRemaining() {
    final serverSecs = widget.tournament.startsInSeconds;
    if (serverSecs > 0) {
      _remaining = Duration(seconds: serverSecs);
    } else {
      final start = widget.tournament.startTime;
      final now = DateTime.now();
      _remaining = (start != null && start.isAfter(now)) ? start.difference(now) : Duration.zero;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tournament;
    final totalSlots = t.slots;
    final joinedSlots = t.slotsFilled;
    final neededSlots = t.playersNeeded;
    final progress = (t.progressPercentage / 100.0).clamp(0.0, 1.0);

    final matchId = t.matchNumber.isNotEmpty ? t.matchNumber : 'No.${t.id}';
    final hours = _remaining.inHours;
    final mins = _remaining.inMinutes.remainder(60);
    final secs = _remaining.inSeconds.remainder(60);

    return Container(
      margin: EdgeInsets.only(bottom: widget.bottomMargin),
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
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Top Row: Match Icon + Title + Tags
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Match Icon Thumbnail loaded from DB via API
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.primary.withOpacity(0.5)),
                ),
                clipBehavior: Clip.antiAlias,
                child: ((t.imageUrl ?? t.categoryImageUrl) != null && (t.imageUrl ?? t.categoryImageUrl)!.isNotEmpty)
                    ? Image.network(
                        (t.imageUrl ?? t.categoryImageUrl)!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _buildFallbackMatchIcon(),
                      )
                    : _buildFallbackMatchIcon(),
              ),
              const SizedBox(width: 12),

              // Title, Match ID & Badges
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.title.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.3,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      t.localStartTimeLabel != null
                          ? '$matchId  •  ${t.localStartTimeLabel}'
                          : matchId,
                      style: const TextStyle(
                        color: AppColors.darkTextSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),

                    // Tags: Map & Type
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E1B13),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: const Color(0xFFD97706), width: 1),
                          ),
                          child: Text(
                            'Map: ${t.map}',
                            style: const TextStyle(
                              color: Color(0xFFF59E0B),
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0C1929),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: const Color(0xFF0284C7), width: 1),
                          ),
                          child: Text(
                            'Type: ${t.type}',
                            style: const TextStyle(
                              color: Color(0xFF38BDF8),
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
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
          const SizedBox(height: 14),

          // 2. Stats Row: Prize, Per Kill, Entry
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatItem('🏆', 'Prize', '${t.prize} BDT'),
              _buildStatItem('🎯', 'Per Kill', '${t.perKill} BDT'),
              _buildStatItem('🗂', 'Entry', '${t.entryFee} BDT'),
            ],
          ),
          const SizedBox(height: 8),

          // 3. VIEW MORE > Link (Triggers Prize Pool Sheet)
          GestureDetector(
            onTap: () => PrizePoolSheet.show(context, t),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'VIEW MORE',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                SizedBox(width: 2),
                Icon(Icons.chevron_right_rounded, color: AppColors.primary, size: 16),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // 4. Progress Bar: Slots & Needed
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Slots: $joinedSlots/$totalSlots',
                style: const TextStyle(
                  color: AppColors.darkTextSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '$neededSlots Players Needed',
                style: const TextStyle(
                  color: AppColors.darkTextSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: const Color(0xFF1E293B),
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ),
          const SizedBox(height: 14),

          // 5. Bottom Row: Join Button & Starts In Timer Box
          Row(
            children: [
              Expanded(
                flex: 4,
                child: SizedBox(
                  height: 42,
                  child: ElevatedButton(
                    onPressed: () {
                      if (t.isCompleted && widget.actionLabel == null) {
                        widget.onTap();
                      } else {
                        (widget.onJoin ?? widget.onTap)();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: widget.actionColor ??
                          (t.isCompleted
                              ? const Color(0xFF334155)
                              : (t.isJoined
                                  ? const Color(0xFF10B981)
                                  : (!t.canJoin ? const Color(0xFF475569) : AppColors.primary))),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      elevation: 0,
                    ),
                    child: Text(
                      widget.actionLabel ??
                          (t.isCompleted
                              ? 'View Results'
                              : (t.isJoined
                                  ? 'Joined ✓'
                                  : (!t.canJoin ? 'Upcoming' : 'Join Now'))),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 6,
                child: Container(
                  height: 42,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0C111C),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: t.isCompleted
                          ? const Color(0xFF334155)
                          : AppColors.primary.withOpacity(0.5),
                      width: 1,
                    ),
                  ),
                  child: t.isCompleted
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.emoji_events_rounded, color: AppColors.accentGold, size: 14),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                t.localStartTimeLabel != null && t.localStartTimeLabel!.isNotEmpty
                                    ? 'ENDED • ${t.localStartTimeLabel}'
                                    : 'MATCH ENDED',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.access_time_rounded, color: AppColors.primary, size: 14),
                            const SizedBox(width: 5),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Text('STARTS IN: ', style: TextStyle(color: AppColors.primary, fontSize: 9, fontWeight: FontWeight.bold)),
                                    Text(
                                      '${hours}h : ${mins.toString().padLeft(2, '0')}m : ${secs.toString().padLeft(2, '0')}s',
                                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                                const Row(
                                  children: [
                                    SizedBox(width: 48),
                                    Text('HRS', style: TextStyle(color: AppColors.darkTextMuted, fontSize: 7)),
                                    SizedBox(width: 12),
                                    Text('MIN', style: TextStyle(color: AppColors.darkTextMuted, fontSize: 7)),
                                    SizedBox(width: 12),
                                    Text('SEC', style: TextStyle(color: AppColors.darkTextMuted, fontSize: 7)),
                                  ],
                                ),
                              ],
                            ),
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

  Widget _buildFallbackMatchIcon() {
    return Stack(
      alignment: Alignment.center,
      children: [
        const Icon(Icons.sports_esports_rounded, color: Colors.white, size: 26),
        Positioned(
          bottom: 2,
          right: 2,
          child: Container(
            padding: const EdgeInsets.all(1.5),
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.local_fire_department, color: Colors.white, size: 8),
          ),
        ),
      ],
    );
  }

  Widget _buildStatItem(String icon, String label, String value) {
    return Row(
      children: [
        Text(icon, style: const TextStyle(fontSize: 12)),
        const SizedBox(width: 4),
        Text(
          '$label: ',
          style: const TextStyle(
            color: AppColors.darkTextSecondary,
            fontSize: 11,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
