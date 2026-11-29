import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/snackbar_utils.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/history_provider.dart';
import '../../../providers/home_provider.dart';
import '../../../providers/notification_provider.dart';
import '../../../providers/wallet_provider.dart';
import '../../widgets/custom_button.dart';

class OtpVerificationScreen extends StatefulWidget {
  final String phone;
  final String purpose;
  final String? name;

  const OtpVerificationScreen({
    super.key,
    required this.phone,
    required this.purpose,
    this.name,
  });

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final _otpController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  int _secondsRemaining = 120;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _secondsRemaining = 120);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
      } else {
        _timer?.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _handleVerify() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    final otp = _otpController.text.trim();
    final auth = context.read<AuthProvider>();

    final success = await auth.verifyOtp(
      phone: widget.phone,
      otp: otp,
      name: widget.name,
    );

    setState(() => _isLoading = false);

    if (!mounted) return;
    if (success) {
      await Future.wait([
        context.read<HomeProvider>().fetchHomeData(),
        context.read<WalletProvider>().fetchWallet(),
        context.read<HistoryProvider>().fetchHistory(),
        context.read<NotificationProvider>().fetchNotifications(),
      ]);
      if (!mounted) return;
      SnackbarUtils.showSuccess(context, 'Login successful! Welcome.');
      context.go('/home');
    } else {
      SnackbarUtils.showError(context, auth.errorMessage ?? 'Invalid verification code.');
    }
  }

  Future<void> _handleResend() async {
    final auth = context.read<AuthProvider>();
    final success = await auth.resendOtp(
      phone: widget.phone,
      purpose: widget.purpose,
    );

    if (!mounted) return;
    if (success) {
      _startTimer();
      SnackbarUtils.showSuccess(context, 'New OTP code sent!');
    } else {
      SnackbarUtils.showError(context, auth.errorMessage ?? 'Failed to resend code.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Verify Mobile Number',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkTextPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'We sent a 6-digit verification code to ${widget.phone}.',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.darkTextSecondary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 32),

                // Debug badge for testing environments
                if (auth.debugOtp != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 24),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.accentGold.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.accentGold.withOpacity(0.5)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.code_rounded, color: AppColors.accentGold, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Debug OTP: ${auth.debugOtp} (Tap to auto-fill)',
                            style: const TextStyle(color: AppColors.accentGold, fontSize: 13, fontWeight: FontWeight.bold),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            _otpController.text = auth.debugOtp!;
                          },
                          child: const Text('Fill', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),

                TextFormField(
                  controller: _otpController,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 12.0,
                    color: AppColors.primary,
                  ),
                  decoration: InputDecoration(
                    counterText: '',
                    hintText: '000000',
                    hintStyle: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 12.0,
                      color: AppColors.darkTextMuted.withOpacity(0.4),
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().length != 6) {
                      return 'Please enter the complete 6-digit code';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 28),

                CustomButton(
                  text: 'Verify & Enter Game',
                  icon: Icons.lock_open_rounded,
                  isLoading: _isLoading,
                  onPressed: _handleVerify,
                ),
                const SizedBox(height: 24),

                Center(
                  child: _secondsRemaining > 0
                      ? Text(
                          'Resend code in ${_secondsRemaining ~/ 60}:${(_secondsRemaining % 60).toString().padLeft(2, '0')}',
                          style: const TextStyle(color: AppColors.darkTextMuted, fontSize: 13),
                        )
                      : TextButton.icon(
                          onPressed: _handleResend,
                          icon: const Icon(Icons.refresh_rounded, size: 18, color: AppColors.primary),
                          label: const Text(
                            'Resend Code',
                            style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
