import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/home_provider.dart';
import '../../../providers/notification_provider.dart';
import '../../../providers/wallet_provider.dart';
import '../../widgets/app_top_bar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentBannerIndex = 0;
  final PageController _pageController = PageController();
  Timer? _autoSlideTimer;

  @override
  void initState() {
    super.initState();
    _startAutoSlide();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _startAutoSlide() {
    _autoSlideTimer?.cancel();
    _autoSlideTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_pageController.hasClients) return;
      final banners = context.read<HomeProvider>().banners;
      if (banners.length <= 1) return;
      final nextIndex = (_currentBannerIndex + 1) % banners.length;
      _pageController.animateToPage(
        nextIndex,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  void _goToBanner(int index) {
    if (!_pageController.hasClients) return;
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOutCubic,
    );
    _startAutoSlide();
  }

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final homeP = context.read<HomeProvider>();
    final walletP = context.read<WalletProvider>();
    final notifP = context.read<NotificationProvider>();
    final authP = context.read<AuthProvider>();

    await Future.wait([
      homeP.fetchHomeData(),
      walletP.fetchWallet(),
      notifP.fetchNotifications(),
    ]);

    if (mounted && _currentBannerIndex >= homeP.banners.length && homeP.banners.isNotEmpty) {
      setState(() => _currentBannerIndex = 0);
    }
    _startAutoSlide();

    if (homeP.user != null && mounted) {
      await authP.updateUserData(homeP.user!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final homeP = context.watch<HomeProvider>();
    final bannerCount = homeP.banners.isNotEmpty ? homeP.banners.length : 1;

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: const AppTopBar(),
      body: RefreshIndicator(
        color: AppColors.primary,
        backgroundColor: AppColors.darkSurface,
        onRefresh: _loadData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Database-Driven Banner Slider
              _buildDepositTutorialBanner(homeP),
              const SizedBox(height: 12),

              // Dot Indicators matching active banner count
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(bannerCount, (index) {
                    final isActive = _currentBannerIndex == index;
                    return GestureDetector(
                      onTap: bannerCount > 1 ? () => _goToBanner(index) : null,
                      behavior: HitTestBehavior.opaque,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: isActive ? 16 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: isActive ? AppColors.primary : const Color(0xFF334155),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 20),

              // 2. Customer Support Card (Dynamic from API support settings)
              _buildSupportCard(context, homeP),
              const SizedBox(height: 20),

              // 3. Featured Game Card (Dynamic title, subtitle & DB images)
              _buildJoinBattleCard(context, homeP),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDepositTutorialBanner(HomeProvider homeP) {
    final banners = homeP.banners;

    return Container(
      height: 165,
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1E293B)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: banners.isEmpty
          ? (homeP.isLoading
              ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
              : _buildFallbackBannerPlaceholder())
          : Listener(
              onPointerDown: (_) => _autoSlideTimer?.cancel(),
              onPointerUp: (_) => _startAutoSlide(),
              onPointerCancel: (_) => _startAutoSlide(),
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (idx) {
                  setState(() => _currentBannerIndex = idx);
                  _startAutoSlide();
                },
                itemCount: banners.length,
                itemBuilder: (context, index) {
                  final banner = banners[index];
                  return Image.network(
                    banner.imageUrl,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return const Center(
                        child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2),
                      );
                    },
                    errorBuilder: (_, __, ___) => _buildFallbackBannerPlaceholder(),
                  );
                },
              ),
            ),
    );
  }

  Widget _buildFallbackBannerPlaceholder() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0F1E36), Color(0xFF1A365D), Color(0xFF0D1B2A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Center(
        child: Icon(Icons.image_outlined, color: AppColors.darkTextMuted, size: 40),
      ),
    );
  }

  Widget _buildSupportCard(BuildContext context, HomeProvider homeP) {
    final support = homeP.support;
    final title = support?.title ?? 'Need any Help?';
    final subtitle = support?.subtitle ?? 'Customer Support';
    final btnLabel = (support?.buttonText ?? 'Contact').replaceAll('>', '').trim();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.darkCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.headset_mic_rounded,
              color: AppColors.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.darkTextSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => context.push('/support'),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.darkSurface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.primary, width: 1.2),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    btnLabel.isNotEmpty ? btnLabel : 'Contact',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJoinBattleCard(BuildContext context, HomeProvider homeP) {
    final bgUrl = homeP.featuredGameImageUrl;
    final iconUrl = homeP.featuredGameIconUrl;

    return GestureDetector(
      onTap: () => context.push('/select-mode'),
      child: Container(
        height: 112,
        decoration: BoxDecoration(
          color: AppColors.darkCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.primary, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.15),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (bgUrl != null && bgUrl.isNotEmpty)
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                width: 210,
                child: Image.network(
                  bgUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.darkCard,
                    AppColors.darkCard.withOpacity(0.92),
                    AppColors.darkCard.withOpacity(0.45),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.42, 0.72, 1.0],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.primary.withOpacity(0.6)),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: (iconUrl != null && iconUrl.isNotEmpty)
                        ? Image.network(
                            iconUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _buildFallbackIconBadge(),
                          )
                        : _buildFallbackIconBadge(),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          homeP.featuredGameTitle,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.2,
                            shadows: [Shadow(color: Colors.black87, blurRadius: 6)],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          homeP.featuredGameSubtitle.toUpperCase(),
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                            shadows: [Shadow(color: Colors.black87, blurRadius: 6)],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFallbackIconBadge() {
    return Stack(
      alignment: Alignment.center,
      children: [
        const Icon(Icons.sports_esports_rounded, color: Colors.white, size: 30),
        Positioned(
          bottom: 4,
          right: 4,
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.local_fire_department, color: Colors.white, size: 10),
          ),
        ),
      ],
    );
  }
}
