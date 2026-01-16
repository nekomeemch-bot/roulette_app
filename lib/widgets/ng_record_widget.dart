import 'package:flutter/material.dart';
import 'package:roulette_app/models/game_models.dart';
import 'package:roulette_app/services/game_state_service.dart';
import 'package:roulette_app/theme/app_theme.dart';
import 'package:roulette_app/widgets/handdrawn_card.dart';

/// NG記録ウィジェット
class NGRecordWidget extends StatefulWidget {
  /// 除外する参加者ID（自分のIDを渡すと、自分で自分のNGを登録できなくなる）
  final String? excludeParticipantId;

  const NGRecordWidget({
    super.key,
    this.excludeParticipantId,
  });

  @override
  State<NGRecordWidget> createState() => _NGRecordWidgetState();
}

class _NGRecordWidgetState extends State<NGRecordWidget> {
  final GameStateService _gameService = GameStateService();

  void _showNGDialog() {
    final config = _gameService.restaurantConfig;
    if (config == null) return;

    showDialog(
      context: context,
      builder: (context) => _NGRecordDialog(
        participants: config.participants,
        defaultAmount: _gameService.ngConfig.defaultNGAmount,
        excludeParticipantId: widget.excludeParticipantId,
      ),
    ).then((_) {
      setState(() {}); // リフレッシュ
    });
  }

  @override
  Widget build(BuildContext context) {
    final records = _gameService.ngRecords;
    final totalSavings = _gameService.totalSavings;

    return HanddrawnCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'NG・貯金システム',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              IconButton(
                icon: const Icon(Icons.add_circle_outline),
                onPressed: _showNGDialog,
                color: AppTheme.primaryPurple,
              ),
            ],
          ),
          const SizedBox(height: 16),
          // 貯金プール
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.accentYellow.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '貯金プール',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  '${totalSavings}円',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryPurple,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // NG記録リスト
          if (records.isEmpty)
            Text(
              'NG記録はありません',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textGray.withValues(alpha: 0.6),
                  ),
            )
          else
            ...records.map((record) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${record.participantNickname}: ${record.amount}円',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ),
                      Text(
                        '${record.timestamp.hour}:${record.timestamp.minute.toString().padLeft(2, '0')}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme.textGray.withValues(alpha: 0.6),
                            ),
                      ),
                    ],
                  ),
                )),
        ],
      ),
    );
  }
}

/// NG記録ダイアログ
class _NGRecordDialog extends StatefulWidget {
  final List<Participant> participants;
  final int defaultAmount;
  final String? excludeParticipantId;

  const _NGRecordDialog({
    required this.participants,
    required this.defaultAmount,
    this.excludeParticipantId,
  });

  @override
  State<_NGRecordDialog> createState() => _NGRecordDialogState();
}

class _NGRecordDialogState extends State<_NGRecordDialog> {
  String? _selectedParticipantId;
  final TextEditingController _amountController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _amountController.text = widget.defaultAmount.toString();
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _recordNG() {
    if (_selectedParticipantId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('参加者を選択してください')),
      );
      return;
    }

    final participant = widget.participants.firstWhere(
      (p) => p.id == _selectedParticipantId,
    );

    final amount = int.tryParse(_amountController.text) ?? widget.defaultAmount;

    final gameService = GameStateService();
    final recordId = gameService.addNGRecord(participant.id, participant.nickname, amount);

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${participant.nickname}のNGを記録しました（${amount}円）'),
        action: SnackBarAction(
          label: 'キャンセル',
          onPressed: () {
            gameService.cancelNGRecord(recordId);
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('NG記録をキャンセルしました'),
                duration: Duration(seconds: 2),
              ),
            );
          },
        ),
        duration: const Duration(seconds: 5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('NG記録'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '誰がNGしましたか？',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          ...widget.participants
              .where((p) => widget.excludeParticipantId == null || p.id != widget.excludeParticipantId)
              .map((p) => RadioListTile<String>(
                    title: Text(p.nickname),
                    value: p.id,
                    groupValue: _selectedParticipantId,
                    onChanged: (value) {
                      setState(() {
                        _selectedParticipantId = value;
                      });
                    },
                  )),
          const SizedBox(height: 16),
          TextField(
            controller: _amountController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: '金額（円）',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('キャンセル'),
        ),
        FilledButton(
          onPressed: _recordNG,
          child: const Text('記録'),
        ),
      ],
    );
  }
}
