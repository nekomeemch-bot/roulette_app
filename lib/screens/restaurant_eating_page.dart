import 'package:flutter/material.dart';
import 'package:roulette_app/services/game_state_service.dart';
import 'package:roulette_app/models/game_models.dart';
import 'package:roulette_app/theme/app_theme.dart';
import 'package:roulette_app/theme/app_design_system.dart';
import 'package:roulette_app/widgets/handdrawn_card.dart';
import 'package:roulette_app/widgets/handdrawn_button.dart';
import 'package:roulette_app/widgets/ng_record_widget.dart';
import 'package:roulette_app/screens/restaurant_gochisosama_page.dart';

/// 飲食店ゲーム：食事中フェーズ画面
class RestaurantEatingPage extends StatelessWidget {
  const RestaurantEatingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final gameService = GameStateService();
    final config = gameService.restaurantConfig;

    return Scaffold(
      backgroundColor: AppTheme.backgroundCream,
      appBar: AppBar(
        title: const Text('食事中'),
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
                      Icons.restaurant,
                      size: 64,
                      color: AppTheme.accentPink,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '食事中',
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'ゆっくりお食事をお楽しみください',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: AppTheme.textGray.withValues(alpha: 0.7),
                          ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              if (config != null) ...[
                const SizedBox(height: 24),
                HanddrawnCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '参加者',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      ...config.participants.map((p) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.person,
                                  color: AppTheme.primaryPurple,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  p.nickname,
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                              ],
                            ),
                          )),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const NGRecordWidget(),
              ],
              const SizedBox(height: 32),
              HanddrawnButton(
                text: '食事が終わったら',
                onPressed: () {
                  gameService.setRestaurantPhase(RestaurantGamePhase.gochisosama);
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const RestaurantGochisosamaPage(),
                    ),
                  );
                },
                width: double.infinity,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
