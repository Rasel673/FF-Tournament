import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/snackbar_utils.dart';
import '../../../data/models/tournament_model.dart';
import '../../../providers/moderator_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class UpdateRoomScreen extends StatefulWidget {
  final int? initialTournamentId;

  const UpdateRoomScreen({super.key, this.initialTournamentId});

  @override
  State<UpdateRoomScreen> createState() => _UpdateRoomScreenState();
}

class _UpdateRoomScreenState extends State<UpdateRoomScreen> {
  final _formKey = GlobalKey<FormState>();
  final _roomIdController = TextEditingController();
  final _passwordController = TextEditingController();

  int? _selectedTournamentId;

  List<TournamentModel> _editableTournaments(ModeratorProvider modP) {
    return modP.moderatorTournaments.where((t) => !t.isCompleted).toList();
  }

  TournamentModel? _findSelected(List<TournamentModel> list) {
    if (_selectedTournamentId == null || list.isEmpty) return null;
    for (final t in list) {
      if (t.id == _selectedTournamentId) return t;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final modP = context.read<ModeratorProvider>();
      await modP.fetchTournaments();
      if (!mounted) return;

      final editable = _editableTournaments(modP);
      if (editable.isNotEmpty) {
        final initial = widget.initialTournamentId != null
            ? editable.firstWhere(
                (t) => t.id == widget.initialTournamentId,
                orElse: () => editable.first,
              )
            : editable.first;

        setState(() {
          _selectedTournamentId = initial.id;
          _roomIdController.text = initial.roomId ?? '';
          _passwordController.text = initial.roomPassword ?? '';
        });
      }
    });
  }

  @override
  void dispose() {
    _roomIdController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submitRoom() async {
    if (!_formKey.currentState!.validate()) return;
    final modP = context.read<ModeratorProvider>();
    final selected = _findSelected(_editableTournaments(modP));
    if (selected == null) {
      SnackbarUtils.showError(context, 'Please select an active/upcoming tournament');
      return;
    }

    final success = await modP.updateRoomDetails(
      selected.id,
      _roomIdController.text.trim(),
      _passwordController.text.trim(),
    );

    if (mounted) {
      if (success) {
        SnackbarUtils.showSuccess(context, modP.successMessage ?? 'Room details updated and push notifications dispatched!');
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
          'UPDATE ROOM CREDENTIALS',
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
              // Notice Box
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.secondary.withOpacity(0.4)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.notifications_active, color: AppColors.secondary, size: 28),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Updating Room ID & Password automatically triggers push notifications and SMS to all registered players!',
                        style: TextStyle(color: Colors.white, fontSize: 12, height: 1.3),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Match Selector
              const Text('SELECT TOURNAMENT',
                  style: TextStyle(fontFamily: 'Rajdhani', fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textSecondary)),
              const SizedBox(height: 8),

              Builder(builder: (context) {
                final editable = _editableTournaments(modP);
                final activeId = _findSelected(editable)?.id;
                if (editable.isEmpty && !modP.isLoading) {
                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border.withOpacity(0.4)),
                    ),
                    child: const Text(
                      'No upcoming or active tournaments available for room updates.',
                      style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                    ),
                  );
                }

                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border.withOpacity(0.4)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      value: activeId,
                      dropdownColor: AppColors.surface,
                      isExpanded: true,
                      hint: const Text('Select Tournament', style: TextStyle(color: AppColors.textMuted)),
                      items: editable
                          .map((t) => DropdownMenuItem<int>(
                                value: t.id,
                                child: Text(
                                  '#${t.matchNumber} - ${t.title} (${t.status.toUpperCase()})',
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: Colors.white, fontSize: 13),
                                ),
                              ))
                          .toList(),
                      onChanged: (id) {
                        if (id == null) return;
                        final picked = editable.firstWhere((t) => t.id == id);
                        setState(() {
                          _selectedTournamentId = id;
                          _roomIdController.text = picked.roomId ?? '';
                          _passwordController.text = picked.roomPassword ?? '';
                        });
                      },
                    ),
                  ),
                );
              }),

              const SizedBox(height: 20),

              CustomTextField(
                controller: _roomIdController,
                label: 'Custom Room ID',
                hint: 'e.g. FF-ROOM-5489210',
                keyboardType: TextInputType.text,
                prefixIcon: Icons.meeting_room_outlined,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Enter Room ID';
                  return null;
                },
              ),

              const SizedBox(height: 16),

              CustomTextField(
                controller: _passwordController,
                label: 'Room Password',
                hint: 'e.g. 1234',
                prefixIcon: Icons.lock_outline,
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Enter Room Password';
                  return null;
                },
              ),

              const SizedBox(height: 28),

              CustomButton(
                text: 'UPDATE & NOTIFY PLAYERS',
                isLoading: modP.isSubmitting,
                onPressed: _submitRoom,
                icon: Icons.send_rounded,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
