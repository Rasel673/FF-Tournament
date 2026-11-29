import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/snackbar_utils.dart';
import '../../../data/models/tournament_model.dart';
import '../../../providers/moderator_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class SubmitResultsScreen extends StatefulWidget {
  final int? tournamentId;

  const SubmitResultsScreen({super.key, this.tournamentId});

  @override
  State<SubmitResultsScreen> createState() => _SubmitResultsScreenState();
}

class _SubmitResultsScreenState extends State<SubmitResultsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _noteController = TextEditingController();

  TournamentModel? _findSelected(List<TournamentModel> list) {
    if (_selectedTournamentId == null || list.isEmpty) return null;
    for (final t in list) {
      if (t.id == _selectedTournamentId) return t;
    }
    return null;
  }

  List<TournamentModel> _submittableTournaments(ModeratorProvider modP) {
    return modP.moderatorTournaments.where((t) => !t.isCompleted).toList();
  }

  void _seedRowsForTournament(TournamentModel t) {
    _noteController.text = t.resultNote ?? '';
    _playerRows.clear();

    if (t.results.isNotEmpty) {
      for (var i = 0; i < t.results.length; i++) {
        final r = t.results[i];
        int? matchedUid;
        for (final jp in t.joinedPlayers) {
          if ((r.playerUid != null && r.playerUid == jp.uid) ||
              (r.playerName != null && r.playerName == jp.name)) {
            matchedUid = jp.userId;
            break;
          }
        }
        final killBonus = r.kills * t.perKill;
        final basePrize = r.prize >= killBonus ? r.prize - killBonus : r.prize;
        _playerRows.add({
          'user_id': matchedUid,
          'player_name': r.playerName ?? '',
          'player_uid': r.playerUid ?? '',
          'position': r.position ?? (i + 1),
          'kills': r.kills,
          'prize': basePrize,
        });
      }
    } else if (t.joinedPlayers.isNotEmpty) {
      for (var i = 0; i < t.joinedPlayers.length; i++) {
        final jp = t.joinedPlayers[i];
        _playerRows.add({
          'user_id': jp.userId,
          'player_name': jp.name,
          'player_uid': jp.uid ?? '',
          'position': i + 1,
          'kills': 0,
          'prize': 0,
        });
      }
    } else {
      for (var i = 0; i < 3; i++) {
        _playerRows.add({
          'user_id': null,
          'player_name': '',
          'player_uid': '',
          'position': i + 1,
          'kills': 0,
          'prize': 0,
        });
      }
    }
    _rowsVersion++;
  }

  void _assignJoinedPlayer(JoinedPlayerItem jp) {
    setState(() {
      final existingIdx = _playerRows.indexWhere(
        (r) => r['user_id'] == jp.userId || (jp.uid != null && r['player_uid'] == jp.uid),
      );
      if (existingIdx != -1) {
        SnackbarUtils.showInfo(context, '${jp.name} is already at Rank #${existingIdx + 1}');
        return;
      }

      final emptyIdx = _playerRows.indexWhere(
        (r) => (r['player_name'] as String).trim().isEmpty && (r['player_uid'] as String).trim().isEmpty,
      );
      if (emptyIdx != -1) {
        _playerRows[emptyIdx]['user_id'] = jp.userId;
        _playerRows[emptyIdx]['player_name'] = jp.name;
        _playerRows[emptyIdx]['player_uid'] = jp.uid ?? '';
      } else {
        _playerRows.add({
          'user_id': jp.userId,
          'player_name': jp.name,
          'player_uid': jp.uid ?? '',
          'position': _playerRows.length + 1,
          'kills': 0,
          'prize': 0,
        });
      }
      _rowsVersion++;
    });
  }

  int? _selectedTournamentId;
  int _rowsVersion = 0;

  // Dynamic result rows
  final List<Map<String, dynamic>> _playerRows = [
    {'user_id': null, 'player_name': '', 'player_uid': '', 'position': 1, 'kills': 0, 'prize': 0},
    {'user_id': null, 'player_name': '', 'player_uid': '', 'position': 2, 'kills': 0, 'prize': 0},
    {'user_id': null, 'player_name': '', 'player_uid': '', 'position': 3, 'kills': 0, 'prize': 0},
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final modP = context.read<ModeratorProvider>();
      await modP.fetchTournaments();
      if (!mounted) return;

      final submittable = _submittableTournaments(modP);
      if (submittable.isNotEmpty) {
        final initial = widget.tournamentId != null
            ? submittable.firstWhere(
                (t) => t.id == widget.tournamentId,
                orElse: () => submittable.first,
              )
            : submittable.first;

        setState(() {
          _selectedTournamentId = initial.id;
          _seedRowsForTournament(initial);
        });
      }
    });
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _addRow() {
    setState(() {
      final nextPos = _playerRows.length + 1;
      _playerRows.add({
        'user_id': null,
        'player_name': '',
        'player_uid': '',
        'position': nextPos,
        'kills': 0,
        'prize': 0,
      });
    });
  }

  Future<void> _submitResults() async {
    final modP = context.read<ModeratorProvider>();
    final selected = _findSelected(_submittableTournaments(modP));
    if (selected == null) {
      SnackbarUtils.showError(context, 'Please select a pending/active tournament');
      return;
    }

    final validRows = <Map<String, dynamic>>[];
    for (var i = 0; i < _playerRows.length; i++) {
      final r = _playerRows[i];
      final name = (r['player_name'] as String? ?? '').trim();
      final uid = (r['player_uid'] as String? ?? '').trim();
      final userId = r['user_id'] as int?;
      if (userId == null && name.isEmpty && uid.isEmpty) continue;

      validRows.add({
        if (userId != null) 'user_id': userId,
        if (name.isNotEmpty) 'player_name': name,
        if (uid.isNotEmpty) 'player_uid': uid,
        'position': (r['position'] as int?) ?? (i + 1),
        'kills': (r['kills'] as int?) ?? 0,
        'prize': (r['prize'] as int?) ?? 0,
      });
    }

    if (validRows.isEmpty) {
      SnackbarUtils.showError(context, 'Please enter at least one registered player result');
      return;
    }

    final success = await modP.submitResults(
      selected.id,
      validRows,
      note: _noteController.text.trim(),
    );

    if (mounted) {
      if (success) {
        SnackbarUtils.showSuccess(context, modP.successMessage ?? 'Results submitted to admin for reward approval!');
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
          'SUBMIT MATCH RESULTS',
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
              // Instructions
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.gold.withOpacity(0.4)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.military_tech, color: AppColors.gold, size: 28),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'After submitting match standings, the admin will verify and disburse prizes to players and your 10% commission to your wallet.',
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
                final submittable = _submittableTournaments(modP);
                final selected = _findSelected(submittable);
                if (submittable.isEmpty && !modP.isLoading) {
                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border.withOpacity(0.4)),
                    ),
                    child: const Text(
                      'No open tournaments pending results. Completed matches are settled.',
                      style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                    ),
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border.withOpacity(0.4)),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          value: selected?.id,
                          dropdownColor: AppColors.surface,
                          isExpanded: true,
                          hint: const Text('Select Tournament', style: TextStyle(color: AppColors.textMuted)),
                          items: submittable
                              .map((t) => DropdownMenuItem<int>(
                                    value: t.id,
                                    child: Text(
                                      '#${t.matchNumber} - ${t.title} (${t.slotsFilled} joined)',
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(color: Colors.white, fontSize: 13),
                                    ),
                                  ))
                              .toList(),
                          onChanged: (id) {
                            if (id == null) return;
                            final picked = submittable.firstWhere((t) => t.id == id);
                            setState(() {
                              _selectedTournamentId = id;
                              _seedRowsForTournament(picked);
                            });
                          },
                        ),
                      ),
                    ),
                    if (selected != null && selected.joinedPlayers.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Text(
                        'JOINED PLAYERS (${selected.joinedPlayers.length}) — TAP TO ADD',
                        style: const TextStyle(
                          fontFamily: 'Rajdhani',
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: AppColors.secondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: selected.joinedPlayers.map((jp) {
                          return ActionChip(
                            backgroundColor: AppColors.surface,
                            side: BorderSide(color: AppColors.primary.withOpacity(0.4)),
                            label: Text(
                              jp.uid != null && jp.uid!.isNotEmpty ? '${jp.name} (${jp.uid})' : jp.name,
                              style: const TextStyle(color: Colors.white, fontSize: 11),
                            ),
                            onPressed: () => _assignJoinedPlayer(jp),
                          );
                        }).toList(),
                      ),
                    ] else if (selected != null && selected.joinedPlayers.isEmpty) ...[
                      const SizedBox(height: 10),
                      const Text(
                        'No players have joined this match yet.',
                        style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                      ),
                    ],
                  ],
                );
              }),

              const SizedBox(height: 20),

              // Results rows
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('PLAYER STANDINGS & KILLS',
                      style: TextStyle(fontFamily: 'Rajdhani', fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white)),
                  TextButton.icon(
                    onPressed: _addRow,
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Add Row'),
                  ),
                ],
              ),

              ..._playerRows.asMap().entries.map((entry) {
                final idx = entry.key;
                final row = entry.value;

                return Container(
                  key: ValueKey('res_row_${_selectedTournamentId ?? 0}_${idx}_$_rowsVersion'),
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border.withOpacity(0.3)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 12,
                            backgroundColor: idx == 0 ? AppColors.gold : AppColors.surfaceLight,
                            child: Text('#${row['position'] ?? (idx + 1)}',
                                style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: idx == 0 ? Colors.black : Colors.white)),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextFormField(
                              initialValue: row['player_name']?.toString() ?? '',
                              decoration: const InputDecoration(
                                hintText: 'Player Name / IGN',
                                isDense: true,
                                border: InputBorder.none,
                              ),
                              style: const TextStyle(color: Colors.white, fontSize: 13),
                              onChanged: (val) => row['player_name'] = val,
                            ),
                          ),
                          if (_playerRows.length > 1)
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              icon: const Icon(Icons.close, size: 16, color: AppColors.textMuted),
                              onPressed: () {
                                setState(() {
                                  _playerRows.removeAt(idx);
                                  for (var p = 0; p < _playerRows.length; p++) {
                                    _playerRows[p]['position'] = p + 1;
                                  }
                                  _rowsVersion++;
                                });
                              },
                            ),
                        ],
                      ),
                      const Divider(color: AppColors.border, height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              initialValue: row['player_uid']?.toString() ?? '',
                              decoration: const InputDecoration(
                                hintText: 'In-Game UID',
                                isDense: true,
                                border: InputBorder.none,
                              ),
                              style: const TextStyle(color: Colors.white, fontSize: 12),
                              onChanged: (val) {
                                row['player_uid'] = val;
                                row['user_id'] = null;
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            width: 70,
                            child: TextFormField(
                              initialValue: row['kills'].toString(),
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                hintText: 'Kills',
                                suffixText: 'K',
                                isDense: true,
                                border: InputBorder.none,
                              ),
                              style: const TextStyle(color: AppColors.secondary, fontSize: 12),
                              onChanged: (val) => row['kills'] = int.tryParse(val) ?? 0,
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            width: 80,
                            child: TextFormField(
                              initialValue: row['prize'].toString(),
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                hintText: 'Prize',
                                prefixText: '৳',
                                isDense: true,
                                border: InputBorder.none,
                              ),
                              style: const TextStyle(color: AppColors.gold, fontSize: 12),
                              onChanged: (val) => row['prize'] = int.tryParse(val) ?? 0,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }),

              const SizedBox(height: 14),

              CustomTextField(
                controller: _noteController,
                label: 'Result Note / Remarks for Admin',
                hint: 'e.g. Bermuda Squad match completed smoothly.',
                maxLines: 2,
              ),

              const SizedBox(height: 24),

              CustomButton(
                text: 'SUBMIT RESULTS FOR REWARD DISBURSEMENT',
                isLoading: modP.isSubmitting,
                onPressed: _submitResults,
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
