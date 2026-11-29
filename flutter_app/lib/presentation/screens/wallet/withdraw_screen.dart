import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/snackbar_utils.dart';
import '../../../data/models/payment_method_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/wallet_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class WithdrawScreen extends StatefulWidget {
  const WithdrawScreen({super.key});

  @override
  State<WithdrawScreen> createState() => _WithdrawScreenState();
}

class _WithdrawScreenState extends State<WithdrawScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _accountController = TextEditingController();

  PaymentMethodModel? _selectedMethod;
  final List<int> _quickAmounts = [100, 200, 500, 1000];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final walletP = context.read<WalletProvider>();
      await walletP.fetchWallet();
      if (mounted && walletP.paymentMethods.isNotEmpty) {
        setState(() {
          _selectedMethod ??= walletP.paymentMethods.first;
        });
      }
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _accountController.dispose();
    super.dispose();
  }

  Future<void> _submitWithdraw() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedMethod == null) {
      SnackbarUtils.showError(context, 'Please select a payout method');
      return;
    }

    final amount = int.tryParse(_amountController.text.trim()) ?? 0;
    final walletP = context.read<WalletProvider>();
    final authP = context.read<AuthProvider>();
    final activeMethod = _selectedMethod ?? (walletP.paymentMethods.isNotEmpty ? walletP.paymentMethods.first : null);
    if (activeMethod == null) {
      SnackbarUtils.showError(context, 'Please select a payout method');
      return;
    }

    await walletP.fetchWallet();
    if (!mounted) return;

    final availableBalance = walletP.wallet != null ? walletP.balance : (authP.user?.balance ?? 0);
    final minWithdraw = walletP.minWithdraw;

    if (amount < minWithdraw) {
      SnackbarUtils.showError(context, 'Minimum withdrawal amount is ৳$minWithdraw');
      return;
    }

    if (amount > availableBalance) {
      SnackbarUtils.showError(context, 'Withdrawal amount exceeds your current balance (৳$availableBalance)');
      return;
    }

    final success = await walletP.withdraw(
      amount: amount,
      method: activeMethod.name,
      accountNumber: _accountController.text.trim(),
    );

    if (mounted) {
      if (success) {
        final updatedUser = authP.user;
        if (updatedUser != null && walletP.wallet != null) {
          await authP.updateUserData(updatedUser.copyWith(balance: walletP.balance));
        }
        if (mounted) {
          SnackbarUtils.showSuccess(context, walletP.successMessage ?? 'Withdrawal requested successfully!');
          Navigator.pop(context);
        }
      } else if (walletP.errorMessage != null) {
        SnackbarUtils.showError(context, walletP.errorMessage!);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final walletP = context.watch<WalletProvider>();
    final authP = context.watch<AuthProvider>();
    final methods = walletP.paymentMethods;
    final displayBalance = walletP.wallet != null ? walletP.balance : (authP.user?.balance ?? 0);
    if (_selectedMethod == null && methods.isNotEmpty) {
      _selectedMethod = methods.first;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: const Text(
          'CASHOUT / WITHDRAW',
          style: TextStyle(
            fontFamily: 'Rajdhani',
            fontWeight: FontWeight.w800,
            fontSize: 18,
            letterSpacing: 1.1,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Available balance card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.gold.withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('AVAILABLE WITHDRAWABLE BALANCE',
                            style: TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        Text(
                          Formatters.currency(displayBalance),
                          style: const TextStyle(
                            fontFamily: 'Rajdhani',
                            fontWeight: FontWeight.w800,
                            fontSize: 26,
                            color: AppColors.gold,
                          ),
                        ),
                      ],
                    ),
                    const Icon(Icons.account_balance_wallet, color: AppColors.gold, size: 36),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Payment method
              const Text(
                'SELECT PAYOUT METHOD',
                style: TextStyle(
                  fontFamily: 'Rajdhani',
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  letterSpacing: 1.1,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 10),

              methods.isEmpty
                  ? const Text('No payout methods available.', style: TextStyle(color: AppColors.textMuted, fontSize: 13))
                  : Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: methods.map((m) {
                        final isSelected = _selectedMethod?.id == m.id || _selectedMethod?.name == m.name;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedMethod = m),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.primary.withOpacity(0.15) : AppColors.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected ? AppColors.primary : AppColors.border.withOpacity(0.4),
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Text(
                              m.name,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: isSelected ? AppColors.primary : Colors.white,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

              const SizedBox(height: 20),

              // Account Number Input
              CustomTextField(
                controller: _accountController,
                label: 'Receiving Account Number',
                hint: '01XXXXXXXXX',
                keyboardType: TextInputType.phone,
                prefixIcon: Icons.phone_android,
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Enter your mobile wallet number';
                  if (val.length < 11) return 'Must be an 11-digit Bangladeshi number';
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Quick Amount Chips
              const Text('QUICK AMOUNTS',
                  style: TextStyle(fontFamily: 'Rajdhani', fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: _quickAmounts.map((amt) {
                  return ActionChip(
                    backgroundColor: AppColors.surface,
                    side: BorderSide(color: AppColors.border.withOpacity(0.4)),
                    label: Text('৳$amt', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    onPressed: () => _amountController.text = amt.toString(),
                  );
                }).toList(),
              ),

              const SizedBox(height: 12),

              CustomTextField(
                controller: _amountController,
                label: 'Withdraw Amount (৳)',
                hint: 'Minimum ৳${walletP.minWithdraw}',
                keyboardType: TextInputType.number,
                prefixIcon: Icons.payments_outlined,
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Enter amount to withdraw';
                  final amt = int.tryParse(val);
                  if (amt == null || amt < walletP.minWithdraw) {
                    return 'Minimum withdrawal is ৳${walletP.minWithdraw}';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              // Note
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border.withOpacity(0.3)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, color: AppColors.gold, size: 18),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Payout requests are typically processed by admin within 1 to 6 hours during active support times.',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              CustomButton(
                text: 'SUBMIT WITHDRAW REQUEST',
                isLoading: walletP.isSubmitting,
                onPressed: _submitWithdraw,
                icon: Icons.send_rounded,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
