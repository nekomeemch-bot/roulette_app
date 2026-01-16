import 'package:flutter/material.dart';
import 'package:roulette_app/services/game_state_service.dart';
import 'package:roulette_app/models/game_models.dart';
import 'package:roulette_app/theme/app_theme.dart';
import 'package:roulette_app/theme/app_design_system.dart';
import 'package:roulette_app/widgets/handdrawn_card.dart';
import 'package:roulette_app/widgets/handdrawn_button.dart';
import 'package:roulette_app/widgets/roulette_widget.dart';
import 'package:roulette_app/screens/restaurant_eating_page.dart';

/// 飲食店ゲーム：初回注文ルーレット画面
class RestaurantInitialOrderPage extends StatefulWidget {
  const RestaurantInitialOrderPage({super.key});

  @override
  State<RestaurantInitialOrderPage> createState() => _RestaurantInitialOrderPageState();
}

class _RestaurantInitialOrderPageState extends State<RestaurantInitialOrderPage> {
  final GameStateService _gameService = GameStateService();
  int? _currentResult;
  bool _isSpinning = false;
  String? _selectedResultText;
  final GlobalKey<RouletteWidgetState> _rouletteKey = GlobalKey<RouletteWidgetState>();
  
  List<String> _getOrderOptions() {
    final config = _gameService.restaurantConfig;
    if (config == null) return [];
    
    final limitType = config.initialOrderLimitType;
    if (limitType == InitialOrderLimitType.amount) {
      final base = config.initialOrderAmount ?? 1000;
      final min = (base * 0.5).round();
      final max = (base * 1.5).round();
      final step = (max - min) ~/ 10;
      return List.generate(11, (i) => '${min + step * i}円');
    } else {
      final base = config.initialOrderCount ?? 3;
      final min = (base * 0.5).round();
      final max = (base * 1.5).round();
      return List.generate(max - min + 1, (i) => '${min + i}品');
    }
  }


  void _spinRoulette() {
    if (_isSpinning) return;

    setState(() {
      _isSpinning = true;
      _currentResult = null;
    });

    final config = _gameService.restaurantConfig;
    if (config == null) return;

    final participant = _gameService.getCurrentParticipant();
    if (participant == null) return;

    // ルーレットを回す
    int result;
    if (config.initialOrderLimitType == InitialOrderLimitType.amount) {
      result = _gameService.spinInitialOrderAmountRoulette();
    } else {
      result = _gameService.spinInitialOrderCountRoulette();
    }

    final unit = config.initialOrderLimitType == InitialOrderLimitType.amount ? '円' : '品';
    final resultText = '$result$unit';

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

  void _nextParticipant() {
    _gameService.moveToNextParticipant();
    setState(() {
      _currentResult = null;
      _selectedResultText = null;
    });
  }

  void _finishInitialOrder() {
    _gameService.setRestaurantPhase(RestaurantGamePhase.eating);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const RestaurantEatingPage(),
      ),
    );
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

    final limitType = config.initialOrderLimitType;

    return Scaffold(
      backgroundColor: AppTheme.backgroundCream,
      appBar: AppBar(
        title: const Text('初回注文ルーレット'),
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
                    const SizedBox(height: 8),
                    Text(
                      '注文可能${limitType == InitialOrderLimitType.amount ? '金額' : '品数'}をルーレットで決定',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.textGray.withValues(alpha: 0.7),
                          ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              // ルーレット表示
              RouletteWidget(
                key: _rouletteKey,
                options: _getOrderOptions(),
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
                  text: '次の人へ',
                  onPressed: _nextParticipant,
                  width: double.infinity,
                  type: ButtonType.outlined,
                ),
                const SizedBox(height: 16),
                HanddrawnButton(
                  text: '初回注文を終了',
                  onPressed: _finishInitialOrder,
                  width: double.infinity,
                  type: ButtonType.outlined,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
