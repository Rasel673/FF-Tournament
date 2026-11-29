import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/snackbar_utils.dart';
import '../../../providers/home_provider.dart';
import '../../../providers/moderator_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class CreateMatchScreen extends StatefulWidget {
  const CreateMatchScreen({super.key});

  @override
  State<CreateMatchScreen> createState() => _CreateMatchScreenState();
}

class _CreateMatchScreenState extends State<CreateMatchScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _entryFeeController = TextEditingController(text: '30');
  final _prizeController = TextEditingController(text: '1008');
  final _perKillController = TextEditingController(text: '10');
  final _slotsController = TextEditingController(text: '48');

  int? _selectedCategoryId;
  String _selectedMap = 'Bermuda';
  String _selectedType = 'Solo';
  DateTime _selectedDate = DateTime.now().add(const Duration(hours: 3));
  TimeOfDay _selectedTime = TimeOfDay.fromDateTime(DateTime.now().add(const Duration(hours: 3)));

  final List<String> _maps = ['Bermuda', 'Purgatory', 'Kalahari', 'Alpine', 'Nextra'];
  final List<String> _types = ['Solo', 'Duo', 'Squad', '4v4'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final homeP = context.read<HomeProvider>();
      await homeP.ensureCategoriesLoaded();
      if (!mounted) return;
      if (homeP.categories.isNotEmpty) {
        setState(() {
          _selectedCategoryId ??= homeP.categories.first.id;
        });
      }
      _apply70Formula();
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _entryFeeController.dispose();
    _prizeController.dispose();
    _perKillController.dispose();
    _slotsController.dispose();
    super.dispose();
  }

  // 70% Reward, 10% Moderator, 20% Admin calculation formula
  void _apply70Formula() {
    final entry = int.tryParse(_entryFeeController.text) ?? 0;
    final slots = int.tryParse(_slotsController.text) ?? 0;
    final totalPool = entry * slots;
    final playerPrize = (totalPool * 0.70).round();
    setState(() {
      _prizeController.text = playerPrize.toString();
    });
  }

  int get _totalPool {
    final entry = int.tryParse(_entryFeeController.text) ?? 0;
    final slots = int.tryParse(_slotsController.text) ?? 0;
    return entry * slots;
  }

  int get _playerPrize => (_totalPool * 0.70).round();
  int get _modEarning => (_totalPool * 0.10).round();

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (date == null) return;

    if (!mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (time == null) return;

    setState(() {
      _selectedDate = DateTime(date.year, date.month, date.day, time.hour, time.minute);
      _selectedTime = time;
    });
  }

  Future<void> _submitTournament() async {
    if (!_formKey.currentState!.validate()) return;

    final modP = context.read<ModeratorProvider>();
    final homeCategories = context.read<HomeProvider>().categories;
    final categoryId = _selectedCategoryId ?? (homeCategories.isNotEmpty ? homeCategories.first.id : null);
    final entry = int.tryParse(_entryFeeController.text.trim()) ?? 0;
    final prize = int.tryParse(_prizeController.text.trim()) ?? 0;
    final perKill = int.tryParse(_perKillController.text.trim()) ?? 0;
    final slots = int.tryParse(_slotsController.text.trim()) ?? 48;

    if (!_selectedDate.isAfter(DateTime.now())) {
      SnackbarUtils.showError(context, 'Start time must be in the future');
      return;
    }

    final data = {
      'title': _titleController.text.trim(),
      if (categoryId != null) 'category_id': categoryId,
      'map': _selectedMap,
      'type': _selectedType,
      'entry_fee': entry,
      'prize': prize,
      'per_kill': perKill,
      'slots': slots,
      'start_time': _selectedDate.toUtc().toIso8601String(),
    };

    final success = await modP.createTournament(data);

    if (mounted) {
      if (success) {
        SnackbarUtils.showSuccess(context, modP.successMessage ?? 'Tournament match arranged successfully!');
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
          'ARRANGE TOURNAMENT',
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
              // Title
              CustomTextField(
                controller: _titleController,
                label: 'Tournament Title',
                hint: 'e.g. Daily Bermuda Rush #12',
                prefixIcon: Icons.sports_esports,
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Enter match title';
                  return null;
                },
              ),

              const SizedBox(height: 14),

              // Category Selector
              Builder(builder: (context) {
                final categories = context.watch<HomeProvider>().categories;
                if (categories.isEmpty) return const SizedBox.shrink();
                final validCatId = categories.any((c) => c.id == _selectedCategoryId)
                    ? _selectedCategoryId
                    : categories.first.id;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Game Category',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border.withOpacity(0.4)),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<int>(
                            value: validCatId,
                            dropdownColor: AppColors.surface,
                            isExpanded: true,
                            items: categories
                                .map((c) => DropdownMenuItem<int>(
                                      value: c.id,
                                      child: Text(c.title, style: const TextStyle(color: Colors.white)),
                                    ))
                                .toList(),
                            onChanged: (val) {
                              if (val != null) setState(() => _selectedCategoryId = val);
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),

              // Category & Map
              Row(
                children: [
                  // Map
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Game Map', style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border.withOpacity(0.4)),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedMap,
                              dropdownColor: AppColors.surface,
                              isExpanded: true,
                              items: _maps.map((m) => DropdownMenuItem(value: m, child: Text(m, style: const TextStyle(color: Colors.white)))).toList(),
                              onChanged: (val) {
                                if (val != null) setState(() => _selectedMap = val);
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Type
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Format', style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border.withOpacity(0.4)),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedType,
                              dropdownColor: AppColors.surface,
                              isExpanded: true,
                              items: _types.map((t) => DropdownMenuItem(value: t, child: Text(t, style: const TextStyle(color: Colors.white)))).toList(),
                              onChanged: (val) {
                                if (val != null) setState(() => _selectedType = val);
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Slots & Entry Fee
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _slotsController,
                      label: 'Total Slots',
                      hint: '48',
                      keyboardType: TextInputType.number,
                      prefixIcon: Icons.people,
                      onChanged: (_) => _apply70Formula(),
                      validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomTextField(
                      controller: _entryFeeController,
                      label: 'Entry Fee (৳)',
                      hint: '30',
                      keyboardType: TextInputType.number,
                      prefixIcon: Icons.payments_outlined,
                      onChanged: (_) => _apply70Formula(),
                      validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // 70 / 10 / 20 Split Banner (Matches user's uploaded revenue split logic)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.primary.withOpacity(0.4)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'ENTRY REVENUE SPLIT (70% - 10% - 20%)',
                          style: TextStyle(fontFamily: 'Rajdhani', fontWeight: FontWeight.w800, fontSize: 13, color: Colors.white),
                        ),
                        InkWell(
                          onTap: _apply70Formula,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(colors: [AppColors.primary, AppColors.secondary]),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.flash_on, color: Colors.white, size: 12),
                                SizedBox(width: 2),
                                Text('Auto 70%', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _buildSplitPill('TOTAL POOL', Formatters.currency(_totalPool), AppColors.surfaceLight, Colors.white),
                        const SizedBox(width: 6),
                        _buildSplitPill('PLAYER PRIZE (70%)', Formatters.currency(_playerPrize), AppColors.success.withOpacity(0.15), AppColors.success),
                        const SizedBox(width: 6),
                        _buildSplitPill('YOUR MOD EARN (10%)', Formatters.currency(_modEarning), AppColors.gold.withOpacity(0.15), AppColors.gold),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Prize & Per Kill
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _prizeController,
                      label: 'Total Prize Pool (৳)',
                      hint: '1008',
                      keyboardType: TextInputType.number,
                      prefixIcon: Icons.emoji_events,
                      validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomTextField(
                      controller: _perKillController,
                      label: 'Per Kill Bounty (৳)',
                      hint: '10',
                      keyboardType: TextInputType.number,
                      prefixIcon: Icons.military_tech,
                      validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Match Schedule Picker
              GestureDetector(
                onTap: _pickDateTime,
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border.withOpacity(0.4)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.schedule, color: AppColors.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Match Start Time', style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                            Text(
                              DateFormat('EEE, dd MMM yyyy - hh:mm a').format(_selectedDate),
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.calendar_today_outlined, color: AppColors.primary, size: 20),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 28),

              CustomButton(
                text: 'PUBLISH TOURNAMENT MATCH',
                isLoading: modP.isSubmitting,
                onPressed: _submitTournament,
                icon: Icons.check_circle_outline,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSplitPill(String title, String val, Color bgColor, Color textColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(title, textAlign: TextAlign.center, style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: textColor)),
            const SizedBox(height: 3),
            Text(val, style: TextStyle(fontFamily: 'Rajdhani', fontWeight: FontWeight.w800, fontSize: 13, color: textColor)),
          ],
        ),
      ),
    );
  }
}
