import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../providers/tournament_provider.dart';
import '../../widgets/app_top_bar.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/match_card.dart';

class MatchesScreen extends StatefulWidget {
  final int? categoryId;
  final String? categoryName;

  const MatchesScreen({
    super.key,
    this.categoryId,
    this.categoryName,
  });

  @override
  State<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends State<MatchesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TournamentProvider>().fetchTournaments(
        categoryId: widget.categoryId,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final tournP = context.watch<TournamentProvider>();
    final titleText = widget.categoryName ?? 'Free Fire Matches';

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: const AppTopBar(),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Sub-header: Back Button & Title
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.darkSurface,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.primary, width: 1.2),
                      ),
                      child: const Icon(Icons.arrow_back, color: AppColors.primary, size: 20),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Text(
                    titleText,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
            ),

            // Tournaments List
            Expanded(
              child: tournP.isLoading && tournP.tournaments.isEmpty
                  ? const Center(
                      child: CircularProgressIndicator(color: AppColors.primary),
                    )
                  : RefreshIndicator(
                      color: AppColors.primary,
                      backgroundColor: AppColors.darkSurface,
                      onRefresh: () => tournP.fetchTournaments(
                        categoryId: widget.categoryId,
                      ),
                      child: tournP.tournaments.isEmpty
                          ? EmptyStateView(
                              icon: Icons.sports_esports_outlined,
                              title: 'No Matches Available',
                              message: 'There are no active matches for $titleText right now.',
                              buttonText: 'Refresh',
                              onButtonPressed: () => tournP.fetchTournaments(
                                categoryId: widget.categoryId,
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              itemCount: tournP.tournaments.length,
                              itemBuilder: (context, index) {
                                final tournament = tournP.tournaments[index];
                                return MatchCard(
                                  tournament: tournament,
                                  onTap: () {
                                    context.push('/matches/${tournament.id}');
                                  },
                                  onJoin: () {
                                    context.push('/matches/${tournament.id}');
                                  },
                                );
                              },
                            ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
