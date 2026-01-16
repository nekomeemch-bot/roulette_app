import 'package:flutter/material.dart';
import 'package:roulette_app/models/game_models.dart';
import 'package:roulette_app/services/game_state_service.dart';
import 'package:roulette_app/theme/app_theme.dart';
import 'package:roulette_app/theme/app_design_system.dart';
import 'package:roulette_app/widgets/handdrawn_card.dart';
import 'package:roulette_app/widgets/handdrawn_button.dart';
import 'package:roulette_app/screens/restaurant_initial_order_page.dart';

/// 飲食店ゲーム：事前設定画面
class RestaurantGameSetupPage extends StatefulWidget {
  const RestaurantGameSetupPage({super.key});

  @override
  State<RestaurantGameSetupPage> createState() => _RestaurantGameSetupPageState();
}

class _RestaurantGameSetupPageState extends State<RestaurantGameSetupPage> {
  int _participantCount = 2;
  final List<TextEditingController> _nicknameControllers = [];
  RestaurantRate _restaurantRate = RestaurantRate.normal;
  InitialOrderLimitType _limitType = InitialOrderLimitType.amount;
  final TextEditingController _amountController = TextEditingController(text: '1000');
  final TextEditingController _countController = TextEditingController(text: '2');
  final TextEditingController _adjustmentAmountController = TextEditingController(text: '500');

  @override
  void initState() {
    super.initState();
    _updateNicknameControllers();
  }

  void _updateNicknameControllers() {
    while (_nicknameControllers.length < _participantCount) {
      _nicknameControllers.add(TextEditingController(text: '参加者${_nicknameControllers.length + 1}'));
    }
    while (_nicknameControllers.length > _participantCount) {
      _nicknameControllers.removeLast().dispose();
    }
    setState(() {});
  }

  @override
  void dispose() {
    for (var controller in _nicknameControllers) {
      controller.dispose();
    }
    _amountController.dispose();
    _countController.dispose();
    _adjustmentAmountController.dispose();
    super.dispose();
  }

  void _startGame() {
    // 参加者リストを作成
    final participants = _nicknameControllers
        .map((controller) => Participant(
              id: DateTime.now().millisecondsSinceEpoch.toString() + controller.text,
              nickname: controller.text.isEmpty ? '参加者' : controller.text,
            ))
        .toList();

    // 設定を作成
    final config = RestaurantGameConfig(
      participantCount: _participantCount,
      participants: participants,
      restaurantRate: _restaurantRate,
      initialOrderLimitType: _limitType,
      initialOrderAmount: _limitType == InitialOrderLimitType.amount
          ? int.tryParse(_amountController.text)
          : null,
      initialOrderCount: _limitType == InitialOrderLimitType.count
          ? int.tryParse(_countController.text)
          : null,
      additionalAdjustmentAmount: int.tryParse(_adjustmentAmountController.text) ?? 500,
    );

    // ゲームを初期化
    GameStateService().initializeRestaurantGame(config);
    GameStateService().setRestaurantPhase(RestaurantGamePhase.initialOrder);

    // 初回注文ルーレット画面へ遷移
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const RestaurantInitialOrderPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundCream,
      appBar: AppBar(
        title: const Text('飲食店ゲーム：設定'),
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDesignSystem.spacingXL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '事前設定',
                style: Theme.of(context).textTheme.displaySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              // 人数設定
              HanddrawnCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '人数',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline),
                          onPressed: () {
                            if (_participantCount > 2) {
                              setState(() {
                                _participantCount--;
                                _updateNicknameControllers();
                              });
                            }
                          },
                        ),
                        Text(
                          '$_participantCount人',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline),
                          onPressed: () {
                            if (_participantCount < 10) {
                              setState(() {
                                _participantCount++;
                                _updateNicknameControllers();
                              });
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // 参加者リスト
              HanddrawnCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '参加者リスト（ニックネーム可）',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    ...List.generate(
                      _participantCount,
                      (index) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: TextField(
                          controller: _nicknameControllers[index],
                          decoration: InputDecoration(
                            labelText: '参加者${index + 1}',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // 店レート
              HanddrawnCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '店レート',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    ...RestaurantRate.values.map((rate) {
                      final labels = {
                        RestaurantRate.cheap: '安',
                        RestaurantRate.normal: '普通',
                        RestaurantRate.expensive: '高',
                      };
                      return RadioListTile<RestaurantRate>(
                        title: Text(labels[rate]!),
                        value: rate,
                        groupValue: _restaurantRate,
                        onChanged: (value) {
                          setState(() {
                            _restaurantRate = value!;
                          });
                        },
                      );
                    }).toList(),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // 初回注文制限方式
              HanddrawnCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '初回注文制限方式',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    RadioListTile<InitialOrderLimitType>(
                      title: const Text('金額指定'),
                      value: InitialOrderLimitType.amount,
                      groupValue: _limitType,
                      onChanged: (value) {
                        setState(() {
                          _limitType = value!;
                        });
                      },
                    ),
                    if (_limitType == InitialOrderLimitType.amount)
                      Padding(
                        padding: const EdgeInsets.only(left: 40, bottom: 12),
                        child: TextField(
                          controller: _amountController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: '金額（円）',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    RadioListTile<InitialOrderLimitType>(
                      title: const Text('品数指定'),
                      value: InitialOrderLimitType.count,
                      groupValue: _limitType,
                      onChanged: (value) {
                        setState(() {
                          _limitType = value!;
                        });
                      },
                    ),
                    if (_limitType == InitialOrderLimitType.count)
                      Padding(
                        padding: const EdgeInsets.only(left: 40, bottom: 12),
                        child: TextField(
                          controller: _countController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: '品数',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // 追加調整額
              HanddrawnCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '追加調整額',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _adjustmentAmountController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: '金額（円）',
                        hintText: 'デフォルト：500円',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '※ 金額に関する制御はすべてユーザー責任',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.textGray.withValues(alpha: 0.6),
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              HanddrawnButton(
                text: 'ゲームを開始',
                onPressed: _startGame,
                width: double.infinity,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
