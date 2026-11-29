import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/snackbar_utils.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/profile_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _gameUidController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    if (user != null) {
      _nameController.text = user.name;
      _gameUidController.text = user.gameUid ?? '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _gameUidController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final profileP = context.read<ProfileProvider>();
    final success = await profileP.updateProfile(
      name: _nameController.text.trim(),
      gameUid: _gameUidController.text.trim(),
    );

    if (mounted) {
      if (success) {
        // Also refresh auth user
        await context.read<AuthProvider>().fetchUser();
        SnackbarUtils.showSuccess(context, 'Profile updated successfully!');
        Navigator.pop(context);
      } else if (profileP.errorMessage != null) {
        SnackbarUtils.showError(context, profileP.errorMessage!);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileP = context.watch<ProfileProvider>();
    final user = context.watch<AuthProvider>().user;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: const Text(
          'EDIT PROFILE & FF UID',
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
              // Avatar Section
              Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 44,
                      backgroundColor: AppColors.primary.withOpacity(0.2),
                      child: const Icon(Icons.person, color: AppColors.primary, size: 50),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.camera_alt, color: Colors.white, size: 16),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Name
              CustomTextField(
                controller: _nameController,
                label: 'Display Name / Full Name',
                hint: 'e.g. Shakib Ahmed',
                prefixIcon: Icons.person_outline,
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Please enter your name';
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Free Fire UID
              CustomTextField(
                controller: _gameUidController,
                label: 'Free Fire In-Game UID',
                hint: 'e.g. 1234567890',
                keyboardType: TextInputType.number,
                prefixIcon: Icons.sports_esports,
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Enter your Free Fire UID to receive prizes';
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Registered phone (read only)
              CustomTextField(
                controller: TextEditingController(text: user?.phone ?? ''),
                label: 'Registered Mobile Number (OTP Verified)',
                prefixIcon: Icons.phone_android,
                enabled: false,
              ),

              const SizedBox(height: 14),

              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.gold.withOpacity(0.3)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, color: AppColors.gold, size: 18),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Make sure your Free Fire UID is 100% accurate. Winning rewards are verified against this UID.',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              CustomButton(
                text: 'SAVE PROFILE',
                isLoading: profileP.isSaving,
                onPressed: _saveProfile,
                icon: Icons.check,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
