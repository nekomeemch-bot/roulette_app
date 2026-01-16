import 'package:flutter/material.dart';
import 'package:roulette_app/theme/app_theme.dart';
import 'package:roulette_app/theme/app_design_system.dart';

/// 手描き風・かわいいボタンウィジェット
class HanddrawnButton extends StatefulWidget {
  /// ボタンのテキスト
  final String text;
  
  /// タップ時のコールバック
  final VoidCallback? onPressed;
  
  /// ボタンのスタイルタイプ
  final ButtonType type;
  
  /// ボタンの幅（nullの場合は親の幅を使用）
  final double? width;
  
  /// ボタンの高さ
  final double? height;

  const HanddrawnButton({
    super.key,
    required this.text,
    this.onPressed,
    this.type = ButtonType.filled,
    this.width,
    this.height,
  });

  @override
  State<HanddrawnButton> createState() => _HanddrawnButtonState();
}

class _HanddrawnButtonState extends State<HanddrawnButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _elevationAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: AppDesignSystem.animationNormal,
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.96,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
      reverseCurve: AppDesignSystem.curveSpringGentle,
    ));

    _elevationAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
      reverseCurve: AppDesignSystem.curveSpringGentle,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    if (widget.onPressed != null) {
      _controller.forward();
    }
  }

  void _handleTapUp(TapUpDetails details) {
    _controller.reverse();
  }

  void _handleTapCancel() {
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final isFilled = widget.type == ButtonType.filled;
    final isEnabled = widget.onPressed != null;
    
    final shadows = isFilled && isEnabled
        ? [
            BoxShadow(
              color: AppTheme.primaryPurple.withValues(alpha: 0.35 * (1 - _elevationAnimation.value)),
              blurRadius: 16 + _elevationAnimation.value * 4,
              offset: Offset(0, 4 + _elevationAnimation.value * 2),
              spreadRadius: 0,
            ),
            BoxShadow(
              color: AppTheme.primaryPurple.withValues(alpha: 0.15 * (1 - _elevationAnimation.value)),
              blurRadius: 8,
              offset: const Offset(0, 2),
              spreadRadius: 0,
            ),
          ]
        : null;

    final buttonContent = AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Container(
            width: widget.width,
            height: widget.height ?? 56,
            decoration: BoxDecoration(
              gradient: isFilled && isEnabled
                  ? AppDesignSystem.primaryGradient
                  : null,
              color: isFilled && !isEnabled
                  ? AppTheme.primaryPurple.withValues(alpha: 0.4)
                  : (isFilled ? null : Colors.transparent),
              borderRadius: BorderRadius.circular(20),
              border: widget.type == ButtonType.outlined
                  ? Border.all(
                      color: isEnabled
                          ? AppTheme.primaryPurple.withValues(alpha: 0.6)
                          : AppTheme.primaryPurple.withValues(alpha: 0.3),
                      width: 2.5,
                    )
                  : null,
              boxShadow: shadows,
            ),
            child: Center(
              child: Text(
                widget.text,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isFilled
                      ? Colors.white
                      : (isEnabled
                          ? AppTheme.primaryPurple
                          : AppTheme.primaryPurple.withValues(alpha: 0.5)),
                ),
              ),
            ),
          ),
        );
      },
    );

    if (isEnabled) {
      return GestureDetector(
        onTapDown: _handleTapDown,
        onTapUp: _handleTapUp,
        onTapCancel: _handleTapCancel,
        onTap: widget.onPressed,
        child: buttonContent,
      );
    }

    return buttonContent;
  }
}

enum ButtonType {
  filled,
  outlined,
}
