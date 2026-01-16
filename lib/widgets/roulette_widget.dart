import 'dart:math';
import 'package:flutter/material.dart';
import 'package:roulette_app/theme/app_theme.dart';
import 'package:roulette_app/theme/app_design_system.dart';

/// ルーレットウィジェット
class RouletteWidget extends StatefulWidget {
  final List<String> options;
  final Function(String)? onResult;
  final String? title;
  final String? selectedResult; // 外部から結果を指定する場合
  final VoidCallback? onSpin; // 外部から回転を制御する場合
  final bool isSpinning; // 外部から回転状態を制御する場合

  const RouletteWidget({
    super.key,
    required this.options,
    this.onResult,
    this.title,
    this.selectedResult,
    this.onSpin,
    this.isSpinning = false,
  });

  @override
  State<RouletteWidget> createState() => RouletteWidgetState();
}

/// ルーレットウィジェットの状態（外部からアクセス可能）
class RouletteWidgetState extends State<RouletteWidget>
    with SingleTickerProviderStateMixin {

  late AnimationController _controller;
  late Animation<double> _rotationAnimation;
  bool _isSpinning = false;
  String? _result;

  @override
  void didUpdateWidget(RouletteWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // isSpinningがtrueになった場合、アニメーションを開始
    if (widget.isSpinning && !_isSpinning && widget.selectedResult != null) {
      startSpinning();
    }
    // selectedResultが変更された場合、結果を更新
    if (widget.selectedResult != null && widget.selectedResult != _result && !_isSpinning) {
      _result = widget.selectedResult;
    }
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );

    _rotationAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.decelerate,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _spin() {
    if (_isSpinning || widget.options.isEmpty) return;

    // 外部から回転を制御する場合
    if (widget.onSpin != null) {
      widget.onSpin!();
      return;
    }

    setState(() {
      _isSpinning = true;
      _result = null;
    });

    // ランダムな回転数（3〜7回転）
    final random = Random();
    final targetIndex = widget.selectedResult != null
        ? widget.options.indexOf(widget.selectedResult!)
        : random.nextInt(widget.options.length);

    _controller.reset();
    _controller.forward().then((_) {
      if (!mounted) return;
      setState(() {
        _isSpinning = false;
        _result = widget.selectedResult ?? widget.options[targetIndex];
      });

      if (widget.onResult != null) {
        widget.onResult!(_result!);
      }
    });
  }

  // 外部から回転を開始（GlobalKey経由で呼び出し可能）
  void startSpinning() {
    if (_isSpinning || widget.options.isEmpty) return;
    setState(() {
      _isSpinning = true;
      _result = null;
    });
    _controller.reset();
    final targetIndex = widget.selectedResult != null
        ? widget.options.indexOf(widget.selectedResult!)
        : Random().nextInt(widget.options.length);
    _controller.forward().then((_) {
      if (!mounted) return;
      setState(() {
        _isSpinning = false;
        _result = widget.selectedResult ?? widget.options[targetIndex];
      });
      if (widget.onResult != null && _result != null) {
        widget.onResult!(_result!);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.options.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.title != null) ...[
          Text(
            widget.title!,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 24),
        ],
        AnimatedBuilder(
          animation: _rotationAnimation,
          builder: (context, child) {
            final angle = _rotationAnimation.value * 2 * pi * 5; // 5回転
            return Transform.rotate(
              angle: angle,
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppTheme.primaryPurple.withValues(alpha: 0.2),
                      AppTheme.accentPink.withValues(alpha: 0.15),
                    ],
                  ),
                  boxShadow: AppDesignSystem.getShadow(4),
                ),
                child: CustomPaint(
                  painter: _RoulettePainter(
                    options: widget.options,
                    selectedIndex: _result != null
                        ? widget.options.indexOf(_result!)
                        : null,
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 32),
        if (_result != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: BoxDecoration(
              color: AppTheme.accentYellow.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _result!,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryPurple,
                  ),
            ),
          ),
          const SizedBox(height: 24),
        ],
        ElevatedButton(
          onPressed: _isSpinning ? null : _spin,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryPurple,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          child: Text(
            _isSpinning ? '回転中...' : 'ルーレットを回す',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

/// ルーレットの描画
class _RoulettePainter extends CustomPainter {
  final List<String> options;
  final int? selectedIndex;

  _RoulettePainter({
    required this.options,
    this.selectedIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;

    final anglePerOption = 2 * pi / options.length;

    for (int i = 0; i < options.length; i++) {
      final startAngle = i * anglePerOption - pi / 2;
      final endAngle = (i + 1) * anglePerOption - pi / 2;

      // 選択されている場合はハイライト
      final isSelected = selectedIndex == i;
      final paint = Paint()
        ..color = isSelected
            ? AppTheme.accentYellow.withValues(alpha: 0.6)
            : (i % 2 == 0
                ? AppTheme.primaryPurple.withValues(alpha: 0.3)
                : AppTheme.accentPink.withValues(alpha: 0.2))
        ..style = PaintingStyle.fill;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        endAngle,
        true,
        paint,
      );

      // テキストを描画
      final textAngle = startAngle + anglePerOption / 2;
      final textRadius = radius * 0.7;
      final textX = center.dx + cos(textAngle) * textRadius;
      final textY = center.dy + sin(textAngle) * textRadius;

      final textPainter = TextPainter(
        text: TextSpan(
          text: options[i],
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isSelected ? AppTheme.primaryPurple : AppTheme.textGray,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(textX - textPainter.width / 2, textY - textPainter.height / 2),
      );
    }

    // 中央の円
    canvas.drawCircle(
      center,
      20,
      Paint()
        ..color = AppTheme.cardWhite
        ..style = PaintingStyle.fill,
    );

    // ポインター
    final pointerPaint = Paint()
      ..color = AppTheme.primaryPurple
      ..style = PaintingStyle.fill;
    final pointerPath = Path()
      ..moveTo(center.dx, center.dy - radius - 10)
      ..lineTo(center.dx - 15, center.dy - radius + 5)
      ..lineTo(center.dx + 15, center.dy - radius + 5)
      ..close();
    canvas.drawPath(pointerPath, pointerPaint);
  }

  @override
  bool shouldRepaint(_RoulettePainter oldDelegate) {
    return oldDelegate.options != options || oldDelegate.selectedIndex != selectedIndex;
  }
}
