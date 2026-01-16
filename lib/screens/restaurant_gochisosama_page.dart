import 'package:flutter/material.dart';
import 'package:roulette_app/services/game_state_service.dart';
import 'package:roulette_app/models/game_models.dart';
import 'package:roulette_app/theme/app_theme.dart';
import 'package:roulette_app/theme/app_design_system.dart';
import 'package:roulette_app/widgets/handdrawn_card.dart';
import 'package:roulette_app/widgets/handdrawn_button.dart';
import 'package:roulette_app/widgets/roulette_widget.dart';
import 'package:roulette_app/screens/restaurant_death_treat_page.dart';

/// 飲食店ゲーム：ご馳走様ルーレット画面（永遠構造）
class RestaurantGochisosamaPage extends StatefulWidget {
  const RestaurantGochisosamaPage({super.key});

  @override
  State<RestaurantGochisosamaPage> createState() => _RestaurantGochisosamaPageState();
}

class _RestaurantGochisosamaPageState extends State<RestaurantGochisosamaPage> {
  final GameStateService _gameService = GameStateService();
  GochisosamaResult? _currentResult;
  bool _isSpinning = false;
  String? _selectedResultText;
  final GlobalKey<RouletteWidgetState> _rouletteKey = GlobalKey<RouletteWidgetState>();
  
  final List<String> _gochisosamaOptions = [
    'ご馳走様（終了許可）',
    '継続：追加1品',
    '継続：+調整額',
  ];

  void _spinRoulette() {
    if (_isSpinning) return;

    setState(() {
      _isSpinning = true;
      _currentResult = null;
    });

    final result = _gameService.spinGochisosamaRoulette();
    final config = _gameService.restaurantConfig;
    
    // ルーレットウィジェットに結果を設定して回転を開始
    final resultText = {
      GochisosamaResult.gochisosama: 'ご馳走様（終了許可）',
      GochisosamaResult.continueAddItem: '継続：追加1品',
      GochisosamaResult.continueAddAmount: '継続：+${config?.additionalAdjustmentAmount ?? 500}円',
    }[result]!;

    setState(() {
      _selectedResultText = resultText;
    });
    
    _rouletteKey.currentState?.startSpinning();
    
    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;
      setState(() {
        _currentResult = result;
        _isSpinning = false;
      });
    });
  }

  void _handleResult(GochisosamaResult result) {
    final participant = _gameService.getCurrentParticipant();
    if (participant == null) return;

    if (result == GochisosamaResult.gochisosama) {
      // ご馳走様が出た
      _gameService.updateParticipant(participant.id, hasFinished: true);

      if (_gameService.areAllParticipantsFinished()) {
        // 全員終了
        _showFinishDialog();
      } else {
        // 次の人へ
        _gameService.moveToNextParticipant();
        setState(() {
          _currentResult = null;
        });
      }
    } else {
      // 継続
      setState(() {
        _currentResult = null;
      });
    }
  }

  void _showFinishDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('全員終了'),
        content: const Text('全員が「ご馳走様」を引きました！\n\n死のおごりルーレットをやりますか？'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context); // ゲーム終了
            },
            child: const Text('やらない'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => const RestaurantDeathTreatPage(),
                ),
              );
            },
            child: const Text('やる'),
          ),
        ],
      ),
    );
  }

  void _retire() {
    final participant = _gameService.getCurrentParticipant();
    if (participant == null) return;

    _gameService.updateParticipant(participant.id, hasRetired: true);

    if (_gameService.areAllParticipantsFinished()) {
      Navigator.pop(context);
    } else {
      _gameService.moveToNextParticipant();
      setState(() {
        _currentResult = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = _gameService.restaurantConfig;
    final participant = _gameService.getCurrentParticipant();

    if (config == null || participant == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('エラー')),
        body: const Center(child: Text('設定が正しくありません')),
      );
    }


    return Scaffold(
      backgroundColor: AppTheme.backgroundCream,
      appBar: AppBar(
        title: const Text('ご馳走様ルーレット'),
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDesignSystem.spacingXL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HanddrawnCard(
                child: Column(
                  children: [
                    Text(
                      '${participant.nickname}さんの番',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // 注意書き
              HanddrawnCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: AppTheme.accentBlue,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '注意書き',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'このルーレットは遊びです。\n店舗状況・予算・周囲への配慮は\n利用者自身の判断で調整してください。',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.textGray.withValues(alpha: 0.8),
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              // ルーレット表示
              RouletteWidget(
                key: _rouletteKey,
                options: _gochisosamaOptions.map((opt) {
                  if (opt == '継続：+調整額') {
                    return '継続：+${config.additionalAdjustmentAmount}円';
                  }
                  return opt;
                }).toList(),
                selectedResult: _selectedResultText,
                isSpinning: _isSpinning,
              ),
              const SizedBox(height: 32),
              if (!_isSpinning && _currentResult == null)
                HanddrawnButton(
                  text: 'ルーレットを回す',
                  onPressed: _spinRoulette,
                  width: double.infinity,
                ),
              if (_isSpinning)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: CircularProgressIndicator(),
                  ),
                ),
              if (_currentResult != null) ...[
                const SizedBox(height: 16),
                HanddrawnButton(
                  text: _currentResult == GochisosamaResult.gochisosama
                      ? '確定'
                      : 'もう一度回す',
                  onPressed: () => _handleResult(_currentResult!),
                  width: double.infinity,
                ),
              ],
              const SizedBox(height: 16),
              HanddrawnButton(
                text: 'リタイア',
                onPressed: _retire,
                width: double.infinity,
                type: ButtonType.outlined,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
