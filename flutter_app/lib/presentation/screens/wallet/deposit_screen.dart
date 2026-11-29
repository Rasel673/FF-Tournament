import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/snackbar_utils.dart';
import '../../../data/models/payment_method_model.dart';
import '../../../providers/wallet_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class DepositScreen extends StatefulWidget {
  const DepositScreen({super.key});

  @override
  State<DepositScreen> createState() => _DepositScreenState();
}

class _DepositScreenState extends State<DepositScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _trxIdController = TextEditingController();
  final _senderPhoneController = TextEditingController();

  PaymentMethodModel? _selectedMethod;
  XFile? _pickedImage;
  File? _screenshotFile;
  final ImagePicker _picker = ImagePicker();

  final List<int> _quickAmounts = [50, 100, 200, 500, 1000];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final walletP = context.read<WalletProvider>();
      if (walletP.paymentMethods.isEmpty) {
        await walletP.fetchWallet();
      }
      if (mounted && walletP.paymentMethods.isNotEmpty) {
        setState(() {
          _selectedMethod = walletP.paymentMethods.first;
        });
      }
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _trxIdController.dispose();
    _senderPhoneController.dispose();
    super.dispose();
  }

  Future<void> _pickScreenshot() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (image != null) {
      setState(() {
        _pickedImage = image;
        _screenshotFile = kIsWeb ? null : File(image.path);
      });
    }
  }

  void _copyNumber(String number) {
    Clipboard.setData(ClipboardData(text: number));
    SnackbarUtils.showSuccess(context, 'Account number copied: $number');
  }

  Future<void> _submitDeposit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedMethod == null) {
      SnackbarUtils.showError(context, 'Please select a payment method');
      return;
    }

    final walletP = context.read<WalletProvider>();
    final minDeposit = walletP.minDeposit;
    final amount = int.tryParse(_amountController.text.trim()) ?? 0;
    if (amount < minDeposit) {
      SnackbarUtils.showError(context, 'Minimum deposit amount is ৳$minDeposit');
      return;
    }
    final success = await walletP.deposit(
      amount: amount,
      method: _selectedMethod!.name,
      trxId: _trxIdController.text.trim(),
      accountNumber: _senderPhoneController.text.trim(),
      screenshot: _screenshotFile,
    );

    if (mounted) {
      if (success) {
        SnackbarUtils.showSuccess(context, walletP.successMessage ?? 'Deposit requested!');
        Navigator.pop(context);
      } else if (walletP.errorMessage != null) {
        SnackbarUtils.showError(context, walletP.errorMessage!);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final walletP = context.watch<WalletProvider>();
    final methods = walletP.paymentMethods;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: const Text(
          'ADD MONEY (DEPOSIT)',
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
              // Step 1: Select payment method
              const Text(
                'STEP 1: SELECT PAYMENT METHOD',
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
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        'No active payment methods configured.',
                        style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                      ),
                    )
                  : Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: methods.map((method) {
                        final isSelected = _selectedMethod?.id == method.id || _selectedMethod?.name == method.name;
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedMethod = method;
                            });
                          },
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
                              method.name,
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

              // Instructions Box
              if (_selectedMethod != null) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.gold.withOpacity(0.4)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'SEND MONEY / CASHOUT TO',
                            style: const TextStyle(
                              fontFamily: 'Rajdhani',
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                              color: AppColors.gold,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.gold.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text('PERSONAL', style: TextStyle(color: AppColors.gold, fontSize: 10, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _selectedMethod!.accountNumber ?? 'Not configured',
                            style: const TextStyle(
                              fontFamily: 'Rajdhani',
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.5,
                              color: Colors.white,
                            ),
                          ),
                          if (_selectedMethod!.accountNumber != null && _selectedMethod!.accountNumber!.isNotEmpty)
                            IconButton(
                              icon: const Icon(Icons.copy, color: AppColors.primary),
                              onPressed: () => _copyNumber(_selectedMethod!.accountNumber!),
                            ),
                        ],
                      ),
                      const Divider(color: AppColors.border, height: 20),
                      const Text(
                        '1. Open your payment app and Send Money to the number above.\n2. Copy the Transaction ID (TrxID).\n3. Fill in the details below and tap "Submit Deposit".',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // Step 2: Form Inputs
              const Text(
                'STEP 2: PAYMENT VERIFICATION',
                style: TextStyle(
                  fontFamily: 'Rajdhani',
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  letterSpacing: 1.1,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 12),

              // Quick Amount Chips
              Wrap(
                spacing: 8,
                children: _quickAmounts.map((amt) {
                  return ActionChip(
                    backgroundColor: AppColors.surface,
                    side: BorderSide(color: AppColors.border.withOpacity(0.4)),
                    label: Text('৳$amt', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    onPressed: () {
                      _amountController.text = amt.toString();
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),

              CustomTextField(
                controller: _amountController,
                label: 'Deposit Amount (৳)',
                hint: 'e.g. 100',
                keyboardType: TextInputType.number,
                prefixIcon: Icons.currency_lira,
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Enter deposit amount';
                  if (int.tryParse(val) == null) return 'Enter valid amount';
                  return null;
                },
              ),

              const SizedBox(height: 14),

              CustomTextField(
                controller: _trxIdController,
                label: 'Transaction ID (TrxID)',
                hint: 'e.g. 9B47X1K9',
                prefixIcon: Icons.tag,
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Enter TrxID from SMS';
                  return null;
                },
              ),

              const SizedBox(height: 14),

              CustomTextField(
                controller: _senderPhoneController,
                label: 'Sender Account Number (Optional)',
                hint: '01XXXXXXXXX',
                keyboardType: TextInputType.phone,
                prefixIcon: Icons.phone_android,
              ),

              const SizedBox(height: 16),

              // Screenshot Picker
              const Text(
                'Payment Screenshot (Optional)',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),

              GestureDetector(
                onTap: _pickScreenshot,
                child: Container(
                  height: 110,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border, style: BorderStyle.solid),
                  ),
                  child: _pickedImage != null
                      ? Stack(
                          fit: StackFit.expand,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: kIsWeb
                                  ? Image.network(_pickedImage!.path, fit: BoxFit.cover)
                                  : Image.file(_screenshotFile!, fit: BoxFit.cover),
                            ),
                            Positioned(
                              top: 6,
                              right: 6,
                              child: CircleAvatar(
                                radius: 14,
                                backgroundColor: Colors.black.withOpacity(0.7),
                                child: IconButton(
                                  padding: EdgeInsets.zero,
                                  icon: const Icon(Icons.close, size: 14, color: Colors.white),
                                  onPressed: () => setState(() {
                                    _pickedImage = null;
                                    _screenshotFile = null;
                                  }),
                                ),
                              ),
                            ),
                          ],
                        )
                      : const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_photo_alternate_outlined, color: AppColors.primary, size: 32),
                            SizedBox(height: 6),
                            Text('Tap to upload receipt screenshot', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                          ],
                        ),
                ),
              ),

              const SizedBox(height: 24),

              CustomButton(
                text: 'SUBMIT DEPOSIT REQUEST',
                isLoading: walletP.isSubmitting,
                onPressed: _submitDeposit,
                icon: Icons.check_circle_outline,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
