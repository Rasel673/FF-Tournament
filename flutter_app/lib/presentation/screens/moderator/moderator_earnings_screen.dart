import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/snackbar_utils.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/moderator_provider.dart';
import '../../../providers/wallet_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class ModeratorEarningsScreen extends StatefulWidget {
  const ModeratorEarningsScreen({super.key});

  @override
  State<ModeratorEarningsScreen> createState() => _ModeratorEarningsScreenState();
}

class _ModeratorEarningsScreenState extends State<ModeratorEarningsScreen> {
  final _amountController = TextEditingController();
  final _accountController = TextEditingController();
  String _selectedMethod = 'bKash';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final modP = context.read<ModeratorProvider>();
      final walletP = context.read<WalletProvider>();
      await Future.wait([
        modP.fetchEarnings(),
        if (walletP.paymentMethods.isEmpty) walletP.fetchWallet(),
      ]);
      if (!mounted) return;
      final methods = walletP.paymentMethods;
      if (methods.isNotEmpty && !methods.any((m) => m.name == _selectedMethod)) {
        setState(() => _selectedMethod = methods.first.name);
      }
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _accountController.dispose();
    super.dispose();
  }

  Future<void> _requestWithdraw() async {
    final modP = context.read<ModeratorProvider>();
    final walletP = context.read<WalletProvider>();
    final authP = context.read<AuthProvider>();
    final earnings = modP.earnings;
    final minWithdraw = earnings?.minWithdraw ?? walletP.minWithdraw;
    final maxWithdrawable = earnings?.availableBalance ?? 0;

    final amount = int.tryParse(_amountController.text.trim()) ?? 0;
    final account = _accountController.text.trim();

    if (amount < minWithdraw) {
      SnackbarUtils.showError(context, 'Minimum cashout is ৳$minWithdraw');
      return;
    }

    if (amount > maxWithdrawable) {
      SnackbarUtils.showError(
        context,
        'Exceeds withdrawable balance (${Formatters.currency(maxWithdrawable)})',
      );
      return;
    }

    if (account.length < 11) {
      SnackbarUtils.showError(context, 'Enter valid 11-digit mobile account');
      return;
    }

    final methods = walletP.paymentMethods.map((m) => m.name).toList();
    final activeMethod = methods.isEmpty || methods.contains(_selectedMethod)
        ? _selectedMethod
        : methods.first;

    final success = await modP.withdrawCommission(amount, activeMethod, account);

    if (success) {
      await Future.wait([
        authP.fetchUser(),
        walletP.fetchWallet(),
      ]);
    }

    if (mounted) {
      if (success) {
        SnackbarUtils.showSuccess(context, modP.successMessage ?? 'Commission payout request submitted to admin!');
        _amountController.clear();
        _accountController.clear();
      } else if (modP.errorMessage != null) {
        SnackbarUtils.showError(context, modP.errorMessage!);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final modP = context.watch<ModeratorProvider>();
    final walletP = context.watch<WalletProvider>();
    final earnings = modP.earnings;
    final methodNames = walletP.paymentMethods.isNotEmpty
        ? walletP.paymentMethods.map((m) => m.name).toList()
        : const ['bKash', 'Nagad', 'Rocket', 'Upay'];
    final currentMethod = methodNames.contains(_selectedMethod) ? _selectedMethod : methodNames.first;
    final minWithdraw = earnings?.minWithdraw ?? walletP.minWithdraw;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: const Text(
          'MODERATOR EARNINGS',
          style: TextStyle(
            fontFamily: 'Rajdhani',
            fontWeight: FontWeight.w800,
            fontSize: 18,
            letterSpacing: 1.1,
          ),
        ),
      ),
      body: modP.isLoading && earnings == null
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : RefreshIndicator(
              color: AppColors.primary,
              backgroundColor: AppColors.surface,
              onRefresh: () => Future.wait([
                modP.fetchEarnings(),
                walletP.fetchWallet(),
              ]),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Balance Hero Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.gold.withOpacity(0.4)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'COMMISSION BALANCE (10% PER MATCH)',
                          style: TextStyle(
                            fontFamily: 'Rajdhani',
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                            color: AppColors.gold,
                            letterSpacing: 1.1,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          Formatters.currency(earnings?.availableBalance ?? 0),
                          style: const TextStyle(
                            fontFamily: 'Rajdhani',
                            fontWeight: FontWeight.w800,
                            fontSize: 32,
                            color: Colors.white,
                          ),
                        ),
                        if (earnings != null && earnings.walletBalance != earnings.moderatorBalance) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Withdrawable wallet limit: ${Formatters.currency(earnings.walletBalance)} • Mod commission pool: ${Formatters.currency(earnings.moderatorBalance)}',
                            style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                          ),
                        ],
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Lifetime: ${Formatters.currency(earnings?.totalEarned ?? 0)}',
                              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                            ),
                            Text(
                              'Pending: ${Formatters.currency(earnings?.pendingPayout ?? 0)} • Done: ${earnings?.completedTournamentsCount ?? 0}',
                              style: const TextStyle(color: AppColors.gold, fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Cashout Request Section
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
                          'REQUEST COMMISSION CASHOUT',
                          style: TextStyle(
                            fontFamily: 'Rajdhani',
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: AppColors.primary,
                            letterSpacing: 1.1,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Method selection (dynamic from active DB payment methods)
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: methodNames.map((m) {
                            final isSel = currentMethod == m;
                            return InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: () => setState(() => _selectedMethod = m),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                decoration: BoxDecoration(
                                  color: isSel ? AppColors.primary.withOpacity(0.15) : AppColors.surfaceLight,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: isSel ? AppColors.primary : AppColors.border.withOpacity(0.3)),
                                ),
                                child: Text(
                                  m,
                                  style: TextStyle(
                                    color: isSel ? AppColors.primary : Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),

                        const SizedBox(height: 14),

                        CustomTextField(
                          controller: _amountController,
                          label: 'Cashout Amount (৳) • Min ৳$minWithdraw',
                          hint: 'e.g. $minWithdraw',
                          keyboardType: TextInputType.number,
                          prefixIcon: Icons.payments_outlined,
                        ),

                        const SizedBox(height: 12),

                        CustomTextField(
                          controller: _accountController,
                          label: 'Receiving Account Number',
                          hint: '01XXXXXXXXX',
                          keyboardType: TextInputType.phone,
                          prefixIcon: Icons.phone_android,
                        ),

                        const SizedBox(height: 16),

                        CustomButton(
                          text: 'SUBMIT WITHDRAW REQUEST',
                          isLoading: modP.isSubmitting,
                          onPressed: _requestWithdraw,
                          icon: Icons.send_rounded,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Moderator Commission History
                  const Text(
                    'EARNINGS & PAYOUT HISTORY',
                    style: TextStyle(
                      fontFamily: 'Rajdhani',
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: Colors.white,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: 12),

                  if (earnings == null || earnings.history.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(24),
                      alignment: Alignment.center,
                      child: const Text('No commission payouts recorded yet.', style: TextStyle(color: AppColors.textMuted)),
                    )
                  else
                    ...earnings.history.map((h) => Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.border.withOpacity(0.3)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(h.title, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 13)),
                                    const SizedBox(height: 2),
                                    Text(
                                      h.isPending
                                          ? '${h.localTimeLabel} • PENDING'
                                          : (h.isRejected ? '${h.localTimeLabel} • REJECTED' : h.localTimeLabel),
                                      style: TextStyle(
                                        color: h.isPending ? AppColors.secondary : AppColors.textMuted,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                h.amount,
                                style: TextStyle(
                                  fontFamily: 'Rajdhani',
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: h.isPositive ? AppColors.gold : const Color(0xFFF87171),
                                ),
                              ),
                            ],
                          ),
                        )),
                ],
              ),
            ),
    );
  }
}
