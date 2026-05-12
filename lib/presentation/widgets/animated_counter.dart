import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_animations.dart';

class AnimatedCounter extends StatefulWidget {
  final int value;
  final int? previousValue;
  final String? label;
  final TextStyle? valueStyle;
  final TextStyle? labelStyle;
  final Color? glowColor;

  const AnimatedCounter({
    super.key,
    required this.value,
    this.previousValue,
    this.label,
    this.valueStyle,
    this.labelStyle,
    this.glowColor,
  });

  @override
  State<AnimatedCounter> createState() => _AnimatedCounterState();
}

class _AnimatedCounterState extends State<AnimatedCounter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _glowAnimation;
  int _displayedValue = 0;
  bool _hasChanged = false;

  @override
  void initState() {
    super.initState();
    _displayedValue = widget.value;
    _controller = AnimationController(
      vsync: this,
      duration: AppConstants.animationCounter,
    );
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.15), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 1.15, end: 1.0), weight: 3),
    ]).animate(CurvedAnimation(
      parent: _controller,
      curve: AppAnimations.bounceCurve,
    ));
    _glowAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 2),
    ]).animate(_controller);
  }

  @override
  void didUpdateWidget(covariant AnimatedCounter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _hasChanged = true;
      _displayedValue = widget.value;
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final glowColor = widget.glowColor ?? AppColors.primary;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          decoration: _hasChanged
              ? BoxDecoration(
                  borderRadius: BorderRadius.circular(AppConstants.radiusMd),
                  boxShadow: [
                    BoxShadow(
                      color: glowColor.withValues(alpha: 0.4 * _glowAnimation.value),
                      blurRadius: 16 * _glowAnimation.value,
                      spreadRadius: 2 * _glowAnimation.value,
                    ),
                  ],
                )
              : null,
          child: Transform.scale(
            scale: _hasChanged ? _scaleAnimation.value : 1.0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _displayedValue.toString(),
                  style: (widget.valueStyle ?? AppTextStyles.monoData).copyWith(
                    color: glowColor,
                  ),
                ),
                if (widget.label != null) ...[
                  const SizedBox(height: AppConstants.spacingXs),
                  Text(
                    widget.label!,
                    style:
                        (widget.labelStyle ?? AppTextStyles.monoLabel).copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
