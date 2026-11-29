import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/wallet_provider.dart';
import '../../widgets/balance_card.dart';
import '../../widgets/empty_state_view.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WalletProvider>().fetchWallet();
    });
  }

  @override
  Widget build(BuildContext context) {
    final walletP = context.watch<WalletProvider>();
    final authP = context.watch<AuthProvider>();
    final displayBalance = walletP.wallet != null ? walletP.balance : (authP.user?.balance ?? 0);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: const Text(
          'MY WALLET',
          style: TextStyle(
            fontFamily: 'Rajdhani',
            fontWeight: FontWeight.w800,
            fontSize: 20,
            letterSpacing: 1.2,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Transaction History',
            onPressed: () => context.push('/wallet/transactions'),
          ),
        ],
      ),
      body: walletP.isLoading && walletP.wallet == null
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : (!authP.isAuthenticated && walletP.wallet == null)
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: EmptyStateView(
                      icon: Icons.account_balance_wallet_outlined,
                      title: 'Sign In Required',
                      message: 'Please sign in with your registered mobile number to view your wallet balance and transactions.',
                      buttonText: 'Sign In',
                      onButtonPressed: () => context.push('/login'),
                    ),
                  ),
                )
              : RefreshIndicator(
              color: AppColors.primary,
              backgroundColor: AppColors.surface,
              onRefresh: () => walletP.fetchWallet(),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Balance Card with Deposit and Withdraw buttons
                  BalanceCard(
                    balance: displayBalance,
                    onDeposit: () => context.push('/wallet/deposit'),
                    onWithdraw: () => context.push('/wallet/withdraw'),
                  ),

                  if (walletP.errorMessage != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.danger.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.danger.withOpacity(0.4)),
                      ),
                      child: Text(
                        walletP.errorMessage!,
                        style: const TextStyle(color: AppColors.danger, fontSize: 12),
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),

                  // Supported Payment Channels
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
                          'ACCEPTED INSTANT PAYMENT METHODS',
                          style: TextStyle(
                            fontFamily: 'Rajdhani',
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            letterSpacing: 1.1,
                          ),
                        ),
                        const SizedBox(height: 12),
                        walletP.paymentMethods.isEmpty
                            ? const Text(
                                'Loading payment methods...',
                                style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                              )
                            : Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                children: walletP.paymentMethods
                                    .map((pm) => _buildPaymentMethodBadge(
                                          pm.name,
                                          _methodColor(pm.name),
                                          _methodIcon(pm.name),
                                        ))
                                    .toList(),
                              ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Recent Transactions Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'RECENT TRANSACTIONS',
                        style: TextStyle(
                          fontFamily: 'Rajdhani',
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          letterSpacing: 1.1,
                          color: Colors.white,
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.push('/wallet/transactions'),
                        child: const Row(
                          children: [
                            Text('View All', style: TextStyle(color: AppColors.primary, fontSize: 13)),
                            Icon(Icons.arrow_forward_ios, size: 12, color: AppColors.primary),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  if (walletP.recentTransactions.isEmpty)
                    EmptyStateView(
                      icon: Icons.receipt_long_outlined,
                      title: 'No Transactions Found',
                      message: 'Add money or participate in matches to view transactions.',
                      buttonText: 'Deposit Now',
                      onButtonPressed: () => context.push('/wallet/deposit'),
                    )
                  else
                    ...walletP.recentTransactions.map((tx) {
                      final isPos = tx.isPositive;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border.withOpacity(0.3)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: (isPos ? AppColors.success : AppColors.primary).withOpacity(0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                isPos ? Icons.arrow_downward : Icons.arrow_upward,
                                color: isPos ? AppColors.success : AppColors.primary,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tx.title,
                                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 13),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${tx.createdAtLabel} ${tx.method != null ? "• ${tx.method}" : ""}',
                                    style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  tx.amount,
                                  style: TextStyle(
                                    fontFamily: 'Rajdhani',
                                    fontWeight: FontWeight.w800,
                                    fontSize: 16,
                                    color: isPos ? AppColors.success : Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: _statusColor(tx.status).withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    tx.status.toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                      color: _statusColor(tx.status),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }),
                ],
              ),
            ),
    );
  }

  Widget _buildPaymentMethodBadge(String name, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 6),
          Text(name, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13)),
        ],
      ),
    );
  }

  Color _methodColor(String name) {
    switch (name.toLowerCase()) {
      case 'bkash':
        return const Color(0xFFD12053);
      case 'nagad':
        return const Color(0xFFF7941D);
      case 'rocket':
        return const Color(0xFF8C3494);
      case 'upay':
        return const Color(0xFF0EA5E9);
      default:
        return AppColors.primary;
    }
  }

  IconData _methodIcon(String name) {
    switch (name.toLowerCase()) {
      case 'bkash':
        return Icons.account_balance;
      case 'nagad':
        return Icons.flash_on;
      case 'rocket':
        return Icons.rocket_launch;
      default:
        return Icons.payments_outlined;
    }
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
      case 'completed':
        return AppColors.success;
      case 'rejected':
      case 'failed':
        return AppColors.danger;
      default:
        return AppColors.gold;
    }
  }
}
