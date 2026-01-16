import 'package:flutter/material.dart';
import 'package:roulette_app/theme/app_theme.dart';
import 'package:roulette_app/theme/app_design_system.dart';

/// 手描き風・かわいいカードウィジェット
class HanddrawnCard extends StatelessWidget {
  /// カードの内容
  final Widget child;
  
  /// カードの内側のパディング
  final EdgeInsets? padding;
  
  /// カードのマージン
  final EdgeInsets? margin;
  
  /// タップ時のコールバック
  final VoidCallback? onTap;

  const HanddrawnCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final card = Container(
      margin: margin ?? const EdgeInsets.symmetric(horizontal: 4),
      padding: padding ?? const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardWhite,
        borderRadius: BorderRadius.circular(AppDesignSystem.radiusXXL),
        border: Border.all(
          color: AppTheme.primaryPurple.withValues(alpha: 0.08),
          width: 1,
        ),
        boxShadow: AppDesignSystem.getShadow(3),
      ),
      child: child,
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: card,
      );
    }

    return card;
  }
}
