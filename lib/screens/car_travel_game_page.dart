import 'package:flutter/material.dart';
import 'package:roulette_app/services/game_state_service.dart';
import 'package:roulette_app/theme/app_theme.dart';
import 'package:roulette_app/theme/app_design_system.dart';
import 'package:roulette_app/widgets/handdrawn_card.dart';
import 'package:roulette_app/widgets/handdrawn_button.dart';
import 'package:roulette_app/widgets/roulette_widget.dart';

/// 車旅行ゲーム：メイン画面
class CarTravelGamePage extends StatefulWidget {
  const CarTravelGamePage({super.key});

  @override
  State<CarTravelGamePage> createState() => _CarTravelGamePageState();
}

class _CarTravelGamePageState extends State<CarTravelGamePage> {
  final GameStateService _gameService = GameStateService();
  bool _isSpinningMission = false;
  bool _isSpinningConstraint = false;
  String? _selectedMissionResult;
  String? _selectedConstraintResult;
  final GlobalKey<RouletteWidgetState> _missionRouletteKey = GlobalKey<RouletteWidgetState>();
  final GlobalKey<RouletteWidgetState> _constraintRouletteKey = GlobalKey<RouletteWidgetState>();

  final List<String> _missionOptions = [
    'ナビゲーターを決める',
    '音楽DJを決める',
    '休憩タイマーを決める',
    '次の休憩場所をルーレットで決める',
    'ランチ場所を運命に委ねる',
    '次の信号まで静かに観察',
    '次の車のナンバーを当てる',
  ];

  final List<String> _constraintOptions = [
    '語尾に「ですわ」をつける',
    '語尾に「〜でござる」をつける',
    '語尾に「〜なのじゃ」をつける',
    '関西弁で話す',
    '江戸っ子口調で話す',
    'お嬢様口調で話す',
    '質問形式のみで会話',
    '必ず「〜だと思う」で終わる',
    '数字を言ってはいけない',
  ];

  void _spinMission() {
    if (_isSpinningMission) return;

    setState(() {
      _isSpinningMission = true;
    });

    final result = _gameService.spinMissionRoulette();

    setState(() {
      _selectedMissionResult = result.content;
    });

    _missionRouletteKey.currentState?.startSpinning();

    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;
      setState(() {
        _isSpinningMission = false;
      });
    });
  }

  void _spinConstraint() {
    if (_isSpinningConstraint) return;

    setState(() {
      _isSpinningConstraint = true;
    });

    final result = _gameService.spinConstraintRoulette();
    final resultText = '${result.content}\n（${result.durationMinutes}分間）';

    setState(() {
      _selectedConstraintResult = resultText;
    });

    _constraintRouletteKey.currentState?.startSpinning();

    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;
      setState(() {
        _isSpinningConstraint = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundCream,
      appBar: AppBar(
        title: const Text('車旅行ゲーム'),
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDesignSystem.spacingXL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '車旅行ゲーム',
                style: Theme.of(context).textTheme.displaySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                '移動中のダレ時間を楽しむ',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppTheme.textGray.withValues(alpha: 0.7),
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              // ミッションルーレット
              HanddrawnCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.assignment,
                          color: AppTheme.accentBlue,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'ミッションルーレット',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    RouletteWidget(
                      key: _missionRouletteKey,
                      options: _missionOptions,
                      selectedResult: _selectedMissionResult,
                      isSpinning: _isSpinningMission,
                    ),
                    const SizedBox(height: 16),
                    HanddrawnButton(
                      text: _isSpinningMission ? '回転中...' : 'ミッションを回す',
                      onPressed: _isSpinningMission ? null : _spinMission,
                      width: double.infinity,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // 縛りルーレット
              HanddrawnCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.lock,
                          color: AppTheme.accentPink,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '縛りルーレット',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    RouletteWidget(
                      key: _constraintRouletteKey,
                      options: _constraintOptions,
                      selectedResult: _selectedConstraintResult,
                      isSpinning: _isSpinningConstraint,
                    ),
                    const SizedBox(height: 16),
                    HanddrawnButton(
                      text: _isSpinningConstraint ? '回転中...' : '縛りを回す',
                      onPressed: _isSpinningConstraint ? null : _spinConstraint,
                      width: double.infinity,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
