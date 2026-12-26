import 'package:flutter/material.dart';

import '../theme/soundruby_theme.dart';

/// Bộ hằng số tốc độ & đường cong chuyển động thống nhất cho **SoundRUBY**
/// (chỉ dùng `transform` & `opacity`, ngân sách `< 300ms`, tôn trọng `disableAnimations`).
class SoundRubyMotion {
  SoundRubyMotion._();

  /// Đường cong ease-out sắc nét (`cubic-bezier(0.23, 1, 0.32, 1)`): vào nhanh, dừng êm.
  static const Curve easeOut = Cubic(0.23, 1.0, 0.32, 1.0);
  static const Duration press = Duration(milliseconds: 120);
  static const Duration fast = Duration(milliseconds: 160);
  static const Duration standard = Duration(milliseconds: 220);
  static const Duration panel = Duration(milliseconds: 240);
  static const Duration reduced = Duration(milliseconds: 90);

  static Duration resolve(BuildContext context, Duration normal) {
    return MediaQuery.disableAnimationsOf(context) ? reduced : normal;
  }
}

/// Phản hồi xúc giác nhẹ khi nhấn xuống (`scale 0.95`, `120ms ease-out`)
/// bằng `Listener` nên không tranh chấp gesture với `InkWell` / `IconButton` bên trong.
class PressableScale extends StatefulWidget {
  const PressableScale({
    super.key,
    required this.child,
    this.pressedScale = 0.95,
    this.enabled = true,
  });

  final Widget child;
  final double pressedScale;
  final bool enabled;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    final activeScale =
        (!widget.enabled || reduced || !_pressed) ? 1.0 : widget.pressedScale;

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: widget.enabled ? (_) => _setPressed(true) : null,
      onPointerUp: widget.enabled ? (_) => _setPressed(false) : null,
      onPointerCancel: widget.enabled ? (_) => _setPressed(false) : null,
      child: AnimatedScale(
        scale: activeScale,
        duration: SoundRubyMotion.press,
        curve: SoundRubyMotion.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Nút Tim (`Favorite`) kèm phản hồi bấm xuống và một nhịp nảy nhẹ (`1.0 -> 1.18 -> 1.0`)
/// chỉ khi người dùng vừa thả tim (`false -> true`), không nảy lại khi cuộn danh sách.
class AnimatedFavoriteIconButton extends StatefulWidget {
  const AnimatedFavoriteIconButton({
    super.key,
    required this.isFavorite,
    required this.onPressed,
    this.iconSize = 20,
    this.visualDensity,
    this.constraints,
  });

  final bool isFavorite;
  final VoidCallback onPressed;
  final double iconSize;
  final VisualDensity? visualDensity;
  final BoxConstraints? constraints;

  @override
  State<AnimatedFavoriteIconButton> createState() =>
      _AnimatedFavoriteIconButtonState();
}

class _AnimatedFavoriteIconButtonState extends State<AnimatedFavoriteIconButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _popController;
  late final Animation<double> _popScale;

  @override
  void initState() {
    super.initState();
    _popController = AnimationController(
      vsync: this,
      duration: SoundRubyMotion.standard,
    );
    _popScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 1.18)
            .chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 55,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.18, end: 1.0)
            .chain(CurveTween(curve: SoundRubyMotion.easeOut)),
        weight: 45,
      ),
    ]).animate(_popController);
  }

  @override
  void didUpdateWidget(covariant AnimatedFavoriteIconButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isFavorite &&
        widget.isFavorite &&
        !MediaQuery.disableAnimationsOf(context)) {
      _popController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _popController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      pressedScale: 0.92,
      child: ScaleTransition(
        scale: _popScale,
        child: IconButton(
          tooltip: widget.isFavorite ? 'Bỏ yêu thích' : 'Yêu thích',
          visualDensity: widget.visualDensity,
          constraints: widget.constraints,
          icon: Icon(
            widget.isFavorite
                ? Icons.favorite_rounded
                : Icons.favorite_border_rounded,
            size: widget.iconSize,
            color: widget.isFavorite ? SoundRubyColors.rubyGlow : null,
          ),
          onPressed: widget.onPressed,
        ),
      ),
    );
  }
}

/// Khung xuất hiện/ẩn đối xứng ở mép đáy (`Slide in` + `Fade`) cho `MiniPlayerBar`.
/// Khi ẩn sẽ unmount hẳn widget con để không tốn chi phí layout/test.
class AnimatedMiniPlayerSlot extends StatelessWidget {
  const AnimatedMiniPlayerSlot({
    super.key,
    required this.visible,
    required this.child,
  });

  final bool visible;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    return AnimatedSwitcher(
      duration: SoundRubyMotion.resolve(context, SoundRubyMotion.panel),
      reverseDuration: SoundRubyMotion.resolve(
        context,
        const Duration(milliseconds: 200),
      ),
      switchInCurve: SoundRubyMotion.easeOut,
      switchOutCurve: SoundRubyMotion.easeOut,
      transitionBuilder: (widget, animation) {
        final fade = FadeTransition(opacity: animation, child: widget);
        if (reduced) return fade;
        final slide = Tween<Offset>(
          begin: const Offset(0, 0.35),
          end: Offset.zero,
        ).animate(animation);
        return SlideTransition(position: slide, child: fade);
      },
      child: visible
          ? RepaintBoundary(
              key: const ValueKey('mini_player_visible'),
              child: child,
            )
          : const SizedBox.shrink(key: ValueKey('mini_player_hidden')),
    );
  }
}
