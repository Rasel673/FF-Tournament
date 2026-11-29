import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/snackbar_utils.dart';
import '../../../providers/moderator_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class ApplyModeratorScreen extends StatefulWidget {
  const ApplyModeratorScreen({super.key});

  @override
  State<ApplyModeratorScreen> createState() => _ApplyModeratorScreenState();
}

class _ApplyModeratorScreenState extends State<ApplyModeratorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _noteController = TextEditingController();
  final _whatsappController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    _whatsappController.dispose();
    super.dispose();
  }

  Future<void> _submitApplication() async {
    if (!_formKey.currentState!.validate()) return;

    final modP = context.read<ModeratorProvider>();
    final note = 'Experience / Notes: ${_noteController.text.trim()}\nWhatsApp Contact: ${_whatsappController.text.trim()}';

    final success = await modP.applyModerator(note: note);

    if (mounted) {
      if (success) {
        SnackbarUtils.showSuccess(context, modP.successMessage ?? 'Application submitted to admin successfully!');
        Navigator.pop(context);
      } else if (modP.errorMessage != null) {
        SnackbarUtils.showError(context, modP.errorMessage!);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final modP = context.watch<ModeratorProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: const Text(
          'APPLY AS MODERATOR',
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
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'MODERATOR PRIVILEGES & REVENUE SHARE',
                      style: TextStyle(
                        fontFamily: 'Rajdhani',
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: AppColors.primary,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      '• Organize & schedule daily Free Fire custom room matches.\n'
                      '• Set Room ID & Room Password (auto-dispatched to registered players).\n'
                      '• Receive 10% moderator commission automatically for every tournament.\n'
                      '• Request withdrawal directly to your bKash/Nagad.',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.4),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              CustomTextField(
                controller: _whatsappController,
                label: 'WhatsApp Active Number',
                hint: '01XXXXXXXXX',
                keyboardType: TextInputType.phone,
                prefixIcon: Icons.chat,
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Enter your active WhatsApp number';
                  return null;
                },
              ),

              const SizedBox(height: 16),

              CustomTextField(
                controller: _noteController,
                label: 'Hosting Experience & Availability',
                hint: 'Tell us about your experience managing custom matches...',
                maxLines: 4,
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Please describe your background';
                  return null;
                },
              ),

              const SizedBox(height: 24),

              CustomButton(
                text: 'SUBMIT APPLICATION TO ADMIN',
                isLoading: modP.isSubmitting,
                onPressed: _submitApplication,
                icon: Icons.send_rounded,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
