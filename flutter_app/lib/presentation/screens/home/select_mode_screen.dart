import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../providers/home_provider.dart';
import '../../widgets/app_top_bar.dart';

class SelectModeScreen extends StatefulWidget {
  const SelectModeScreen({super.key});

  @override
  State<SelectModeScreen> createState() => _SelectModeScreenState();
}

class _SelectModeScreenState extends State<SelectModeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HomeProvider>().ensureCategoriesLoaded();
    });
  }

  @override
  Widget build(BuildContext context) {
    final homeP = context.watch<HomeProvider>();
    final categories = homeP.categories;

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: const AppTopBar(),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Sub-header: Back Arrow & Select Mode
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
                  const Text(
                    'Select Mode',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
            ),

            // Grid of Modes Loaded from Database via API
            Expanded(
              child: homeP.isLoading && categories.isEmpty
                  ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                  : RefreshIndicator(
                      color: AppColors.primary,
                      backgroundColor: AppColors.darkSurface,
                      onRefresh: () => homeP.fetchHomeData(),
                      child: GridView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          childAspectRatio: 0.92,
                        ),
                        itemCount: categories.length,
                        itemBuilder: (context, index) {
                          final cat = categories[index];
                          final title = cat.title;
                          final countText = cat.matchesLabel.isNotEmpty
                              ? cat.matchesLabel
                              : '${cat.tournamentsCount} matches available';

                          return GestureDetector(
                            onTap: () {
                              context.push('/matches', extra: {
                                'categoryId': cat.id,
                                'categoryName': title,
                              });
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                color: AppColors.darkCard,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppColors.primary, width: 1.2),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withOpacity(0.12),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Top Banner Art from Database
                                  Expanded(
                                    child: Container(
                                      width: double.infinity,
                                      color: const Color(0xFF161E2E),
                                      child: (cat.imageUrl != null && cat.imageUrl!.isNotEmpty)
                                          ? Image.network(
                                              cat.imageUrl!,
                                              fit: BoxFit.cover,
                                              loadingBuilder: (ctx, child, prog) {
                                                if (prog == null) return child;
                                                return const Center(
                                                  child: CircularProgressIndicator(
                                                    strokeWidth: 2,
                                                    color: AppColors.primary,
                                                  ),
                                                );
                                              },
                                              errorBuilder: (_, __, ___) => _buildFallbackBanner(),
                                            )
                                          : _buildFallbackBanner(),
                                    ),
                                  ),

                                  // Mode Title & Available Matches
                                  Container(
                                    width: double.infinity,
                                    color: AppColors.darkCard,
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.center,
                                      children: [
                                        Text(
                                          title.toUpperCase(),
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 0.5,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          countText,
                                          style: const TextStyle(
                                            color: AppColors.darkTextSecondary,
                                            fontSize: 11,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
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

  Widget _buildFallbackBanner() {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.2),
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.primary.withOpacity(0.5)),
        ),
        child: const Icon(Icons.sports_esports_rounded, color: Colors.white, size: 28),
      ),
    );
  }
}
