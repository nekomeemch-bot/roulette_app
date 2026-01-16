import 'package:flutter/material.dart';
import 'package:roulette_app/services/game_state_service.dart';
import 'package:roulette_app/theme/app_theme.dart';
import 'package:roulette_app/theme/app_design_system.dart';
import 'package:roulette_app/widgets/handdrawn_card.dart';
import 'package:roulette_app/widgets/handdrawn_button.dart';
import 'package:roulette_app/widgets/roulette_widget.dart';

/// 飲食店ゲーム：死のおごりルーレット画面
class RestaurantDeathTreatPage extends StatefulWidget {
  const RestaurantDeathTreatPage({super.key});

  @override
  State<RestaurantDeathTreatPage> createState() => _RestaurantDeathTreatPageState();
}

class _RestaurantDeathTreatPageState extends State<RestaurantDeathTreatPage> {
  final GameStateService _gameService = GameStateService();
  String? _currentResult;
  bool _isSpinning = false;
  String? _selectedResultText;
  final GlobalKey<RouletteWidgetState> _rouletteKey = GlobalKey<RouletteWidgetState>();
  final List<String> _rouletteOptions = [
    '全員でおごり',
    '運転手がおごり',
    '最年長がおごり',
    '最年少がおごり',
    'ランダム1人がおごり',
  ];

  void _spinRoulette() {
    if (_isSpinning) return;

    setState(() {
      _isSpinning = true;
      _currentResult = null;
    });

    final result = _gameService.spinDeathTreatRoulette();

    setState(() {
      _selectedResultText = result;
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

  void _finish() {
    // ゲーム終了 - モード選択画面に戻る
    _gameService.reset();
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundCream,
      appBar: AppBar(
        title: const Text('死のおごりルーレット'),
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
                    const Icon(
                      Icons.celebration,
                      size: 64,
                      color: AppTheme.accentPink,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '死のおごりルーレット',
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '最後の運命を決めます',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: AppTheme.textGray.withValues(alpha: 0.7),
                          ),
                      textAlign: TextAlign.center,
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
                      'このルーレットは遊びです。\n予算・周囲への配慮は\n利用者自身の判断で調整してください。',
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
                options: _rouletteOptions,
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
              if (_currentResult != null) ...[
                HanddrawnButton(
                  text: 'ゲーム終了',
                  onPressed: _finish,
                  width: double.infinity,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}