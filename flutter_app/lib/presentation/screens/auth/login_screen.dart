import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/snackbar_utils.dart';
import '../../../providers/auth_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final remembered = context.read<AuthProvider>().storageService.getRememberedPhone();
    if (remembered != null && remembered.isNotEmpty) {
      _phoneController.text = remembered;
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _handleSendOtp() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    final phone = _phoneController.text.trim();

    final auth = context.read<AuthProvider>();
    final success = await auth.sendOtp(
      phone: phone,
      purpose: 'login',
    );

    setState(() => _isLoading = false);

    if (!mounted) return;
    if (success) {
      SnackbarUtils.showSuccess(context, 'Verification code sent to your phone!');
      context.push('/verify-otp', extra: {
        'phone': phone,
        'purpose': 'login',
      });
    } else {
      SnackbarUtils.showError(context, auth.errorMessage ?? 'Failed to send OTP.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                Center(
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      gradient: AppColors.flameGradient,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.4),
                          blurRadius: 20,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.local_fire_department_rounded, size: 40, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 32),
                const Text(
                  'Welcome Back, Warrior!',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkTextPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Enter your mobile number to receive a secure login OTP code.',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.darkTextSecondary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 32),

                CustomTextField(
                  controller: _phoneController,
                  label: 'Mobile Number',
                  hint: '018XXXXXXXX',
                  prefixIcon: Icons.phone_android_rounded,
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your mobile number';
                    }
                    final regExp = RegExp(r'^01[3-9]\d{8}$');
                    if (!regExp.hasMatch(value.trim())) {
                      return 'Enter a valid 11-digit Bangladeshi number (e.g., 01833025822)';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 28),

                CustomButton(
                  text: 'Send Verification Code',
                  icon: Icons.send_rounded,
                  isLoading: _isLoading,
                  onPressed: _handleSendOtp,
                ),
                const SizedBox(height: 28),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Don't have an account? ",
                      style: TextStyle(color: AppColors.darkTextSecondary, fontSize: 14),
                    ),
                    GestureDetector(
                      onTap: () => context.push('/register'),
                      child: const Text(
                        'Register Now',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 40),

                // Info card for security
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.darkSurface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.darkBorder),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.shield_outlined, color: AppColors.accentGold, size: 22),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Passwordless login: No password required. We secure your account via fast mobile notification/SMS OTP.',
                          style: TextStyle(color: AppColors.darkTextMuted, fontSize: 12, height: 1.3),
                        ),
                      ),
                    ],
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
