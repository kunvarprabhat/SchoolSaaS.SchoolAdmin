import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Reusable suite of 10 tactile UI/UX micro-interactions & motion patterns:
/// 1. SkeletonHandoff
/// 2. TabPillGlide
/// 3. LiquidHeartButton
/// 4. SharedElementHero
/// 5. VelocityTiltList / VelocityTiltCard
/// 6. HapticDetents
/// 7. NumberRollText
/// 8. StackRecedeScope / showStackRecedeModal
/// 9. HoldToConfirmButton
/// 10. ProgressActionButton

// ─────────────────────────────────────────────────────────────────────────────
// 6. HAPTIC DETENTS
// ─────────────────────────────────────────────────────────────────────────────
class HapticDetents {
  const HapticDetents._();

  static Future<void> selection() => HapticFeedback.selectionClick();
  static Future<void> light() => HapticFeedback.lightImpact();
  static Future<void> medium() => HapticFeedback.mediumImpact();
  static Future<void> heavy() => HapticFeedback.heavyImpact();
  static Future<void> vibrate() => HapticFeedback.vibrate();
}

// ─────────────────────────────────────────────────────────────────────────────
// 1. SKELETON HANDOFF
// ─────────────────────────────────────────────────────────────────────────────
class SkeletonHandoff extends StatelessWidget {
  final bool isLoading;
  final Widget skeleton;
  final Widget child;
  final Duration duration;

  const SkeletonHandoff({
    super.key,
    required this.isLoading,
    required this.skeleton,
    required this.child,
    this.duration = const Duration(milliseconds: 320),
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: duration,
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (widget, animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.02),
              end: Offset.zero,
            ).animate(animation),
            child: widget,
          ),
        );
      },
      child: isLoading
          ? KeyedSubtree(key: const ValueKey('skeleton'), child: skeleton)
          : KeyedSubtree(key: const ValueKey('content'), child: child),
    );
  }
}

class MotionShimmerBox extends StatefulWidget {
  final double width;
  final double height;
  final double borderRadius;

  const MotionShimmerBox({
    super.key,
    this.width = double.infinity,
    this.height = 16,
    this.borderRadius = 8,
  });

  @override
  State<MotionShimmerBox> createState() => _MotionShimmerBoxState();
}

class _MotionShimmerBoxState extends State<MotionShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark ? Colors.grey.shade800 : Colors.grey.shade300;
    final highlightColor = isDark ? Colors.grey.shade700 : Colors.grey.shade100;

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final shift = (_controller.value * 2) - 1;
          return Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              gradient: LinearGradient(
                begin: Alignment(-1.0 + shift, -0.3),
                end: Alignment(1.0 + shift, 0.3),
                colors: [baseColor, highlightColor, baseColor],
                stops: const [0.1, 0.5, 0.9],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 2. TAB PILL GLIDE
// ─────────────────────────────────────────────────────────────────────────────
class TabPillGlide extends StatelessWidget {
  final List<String> tabs;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final Color? activeColor;
  final Color? backgroundColor;
  final double height;
  final bool enableHaptics;

  const TabPillGlide({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
    this.activeColor,
    this.backgroundColor,
    this.height = 42,
    this.enableHaptics = true,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bg = backgroundColor ?? scheme.surfaceContainerHighest.withValues(alpha: 0.65);
    final pill = activeColor ?? scheme.primary;
    final count = tabs.isEmpty ? 1 : tabs.length;
    final safeIndex = selectedIndex.clamp(0, count - 1);

    return Container(
      height: height,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(height / 2),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final itemWidth = constraints.maxWidth / count;
          return Stack(
            children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutBack,
                left: itemWidth * safeIndex,
                top: 0,
                bottom: 0,
                width: itemWidth,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: pill,
                    borderRadius: BorderRadius.circular((height - 8) / 2),
                    boxShadow: [
                      BoxShadow(
                        color: pill.withValues(alpha: 0.25),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: List.generate(tabs.length, (i) {
                  final active = i == safeIndex;
                  return Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular((height - 8) / 2),
                      onTap: () {
                        if (enableHaptics) HapticDetents.selection();
                        onChanged(i);
                      },
                      child: Center(
                        child: AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 200),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                            color: active ? Colors.white : scheme.onSurfaceVariant,
                          ),
                          child: Text(
                            tabs[i],
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 3. LIQUID HEART
// ─────────────────────────────────────────────────────────────────────────────
class LiquidHeartButton extends StatefulWidget {
  final bool isLiked;
  final ValueChanged<bool> onChanged;
  final Color activeColor;
  final Color inactiveColor;
  final double size;

  const LiquidHeartButton({
    super.key,
    required this.isLiked,
    required this.onChanged,
    this.activeColor = const Color(0xFFE11D48),
    this.inactiveColor = const Color(0xFF94A3B8),
    this.size = 28,
  });

  @override
  State<LiquidHeartButton> createState() => _LiquidHeartButtonState();
}

class _LiquidHeartButtonState extends State<LiquidHeartButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 480),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    final next = !widget.isLiked;
    HapticDetents.light();
    if (next) {
      _controller.forward(from: 0);
    }
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      behavior: HitTestBehavior.opaque,
      child: RepaintBoundary(
        child: SizedBox(
          width: widget.size * 1.6,
          height: widget.size * 1.6,
          child: AnimatedBuilder(
            animation: _controller,
            child: Icon(
              widget.isLiked
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: widget.isLiked
                  ? widget.activeColor
                  : widget.inactiveColor,
              size: widget.size,
            ),
            builder: (context, iconChild) {
              final t = _controller.value;
              final scale = t == 0
                  ? 1.0
                  : 1.0 + math.sin(t * math.pi) * 0.35 * (1 - t * 0.3);
              return Stack(
                alignment: Alignment.center,
                children: [
                  if (t > 0 && t < 1)
                    CustomPaint(
                      size: Size.square(widget.size * 1.6),
                      painter: _HeartBurstPainter(
                        progress: t,
                        color: widget.activeColor,
                      ),
                    ),
                  Transform.scale(
                    scale: scale,
                    child: iconChild,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _HeartBurstPainter extends CustomPainter {
  final double progress;
  final Color color;

  _HeartBurstPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width / 2;
    final paint = Paint()
      ..color = color.withValues(alpha: (1 - progress).clamp(0.0, 1.0))
      ..style = PaintingStyle.fill;

    const count = 8;
    for (int i = 0; i < count; i++) {
      final angle = (2 * math.pi / count) * i;
      final r = maxRadius * (0.35 + progress * 0.65);
      final dotRadius = (1 - progress) * 3.5;
      final offset = Offset(
        center.dx + math.cos(angle) * r,
        center.dy + math.sin(angle) * r,
      );
      canvas.drawCircle(offset, dotRadius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _HeartBurstPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

// ─────────────────────────────────────────────────────────────────────────────
// 4. SHARED ELEMENT HERO
// ─────────────────────────────────────────────────────────────────────────────
class SharedElementHero extends StatelessWidget {
  final Object tag;
  final Widget child;
  final double borderRadius;

  const SharedElementHero({
    super.key,
    required this.tag,
    required this.child,
    this.borderRadius = 12,
  });

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: tag,
      flightShuttleBuilder: (flightContext, animation, direction, fromCtx, toCtx) {
        final target = direction == HeroFlightDirection.push ? toCtx.widget : fromCtx.widget;
        return Material(
          color: Colors.transparent,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(borderRadius),
            child: target,
          ),
        );
      },
      child: Material(
        color: Colors.transparent,
        child: child,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 5. VELOCITY TILT
// ─────────────────────────────────────────────────────────────────────────────
class VelocityTiltList extends StatefulWidget {
  final Widget child;
  final double maxTiltRadians;

  const VelocityTiltList({
    super.key,
    required this.child,
    this.maxTiltRadians = 0.06,
  });

  @override
  State<VelocityTiltList> createState() => _VelocityTiltListState();
}

class _VelocityTiltListState extends State<VelocityTiltList> {
  double _tilt = 0;

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification is ScrollUpdateNotification) {
          final delta = notification.scrollDelta ?? 0;
          final nextTilt = (delta / 250).clamp(
            -widget.maxTiltRadians,
            widget.maxTiltRadians,
          );
          if ((nextTilt - _tilt).abs() > 0.002) {
            setState(() => _tilt = nextTilt);
          }
        } else if (notification is ScrollEndNotification && _tilt != 0) {
          setState(() => _tilt = 0);
        }
        return false;
      },
      child: _VelocityTiltScope(
        tilt: _tilt,
        child: widget.child,
      ),
    );
  }
}

class _VelocityTiltScope extends InheritedWidget {
  final double tilt;

  const _VelocityTiltScope({required this.tilt, required super.child});

  static double of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_VelocityTiltScope>()?.tilt ?? 0;
  }

  @override
  bool updateShouldNotify(covariant _VelocityTiltScope oldWidget) =>
      oldWidget.tilt != tilt;
}

class VelocityTiltCard extends StatelessWidget {
  final Widget child;
  final Duration duration;

  const VelocityTiltCard({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 140),
  });

  @override
  Widget build(BuildContext context) {
    final tilt = _VelocityTiltScope.of(context);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: tilt),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, angle, childWidget) {
        final matrix = Matrix4.identity()
          ..setEntry(3, 2, 0.001)
          ..rotateX(angle);
        return Transform(
          alignment: Alignment.center,
          transform: matrix,
          child: childWidget,
        );
      },
      child: child,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 7. NUMBER ROLL
// ─────────────────────────────────────────────────────────────────────────────
class NumberRollText extends StatelessWidget {
  final num value;
  final String prefix;
  final String suffix;
  final int fractionDigits;
  final TextStyle? style;
  final Duration duration;

  const NumberRollText({
    super.key,
    required this.value,
    this.prefix = '',
    this.suffix = '',
    this.fractionDigits = 0,
    this.style,
    this.duration = const Duration(milliseconds: 520),
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: value.toDouble()),
        duration: duration,
        curve: Curves.easeOutCubic,
        builder: (context, animatedVal, _) {
          final formatted = fractionDigits > 0
              ? animatedVal.toStringAsFixed(fractionDigits)
              : animatedVal.round().toString();
          return Text('$prefix$formatted$suffix', style: style);
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 8. STACK RECEDE
// ─────────────────────────────────────────────────────────────────────────────
class StackRecedeController extends ChangeNotifier {
  bool _receded = false;
  bool get isReceded => _receded;

  void setReceded(bool value) {
    if (_receded == value) return;
    _receded = value;
    notifyListeners();
  }
}

class StackRecedeScope extends StatefulWidget {
  final StackRecedeController controller;
  final Widget child;

  const StackRecedeScope({
    super.key,
    required this.controller,
    required this.child,
  });

  @override
  State<StackRecedeScope> createState() => _StackRecedeScopeState();
}

class _StackRecedeScopeState extends State<StackRecedeScope> {
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, child) {
        final receded = widget.controller.isReceded;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          transformAlignment: Alignment.center,
          transform: Matrix4.diagonal3Values(
            receded ? 0.94 : 1.0,
            receded ? 0.94 : 1.0,
            1.0,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(receded ? 20 : 0),
          ),
          clipBehavior: receded ? Clip.antiAlias : Clip.none,
          child: receded
              ? ColorFiltered(
                  colorFilter: ColorFilter.mode(
                    Colors.black.withValues(alpha: 0.14),
                    BlendMode.darken,
                  ),
                  child: child,
                )
              : child,
        );
      },
      child: widget.child,
    );
  }
}

Future<T?> showStackRecedeModal<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  StackRecedeController? controller,
  bool isScrollControlled = true,
}) async {
  controller?.setReceded(true);
  HapticDetents.light();
  try {
    return await showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: builder,
    );
  } finally {
    controller?.setReceded(false);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 9. HOLD TO CONFIRM
// ─────────────────────────────────────────────────────────────────────────────
class HoldToConfirmButton extends StatefulWidget {
  final String label;
  final VoidCallback onConfirmed;
  final Duration holdDuration;
  final Color color;
  final IconData icon;

  const HoldToConfirmButton({
    super.key,
    required this.label,
    required this.onConfirmed,
    this.holdDuration = const Duration(milliseconds: 1100),
    this.color = const Color(0xFFDC2626),
    this.icon = Icons.delete_forever_rounded,
  });

  @override
  State<HoldToConfirmButton> createState() => _HoldToConfirmButtonState();
}

class _HoldToConfirmButtonState extends State<HoldToConfirmButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.holdDuration,
  )..addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        HapticDetents.heavy();
        widget.onConfirmed();
        _controller.reset();
      }
    });

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPressStart: (_) {
        HapticDetents.light();
        _controller.forward(from: 0);
      },
      onLongPressEnd: (_) {
        if (_controller.status != AnimationStatus.completed) {
          _controller.reverse();
        }
      },
      onLongPressCancel: () => _controller.reverse(),
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          child: Container(
            height: 48,
            decoration: BoxDecoration(
              color: widget.color.withValues(alpha: 0.12),
              border: Border.all(color: widget.color.withValues(alpha: 0.45)),
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          builder: (context, backgroundChild) {
            return ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Stack(
                children: [
                  backgroundChild!,
                  Positioned.fill(
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: _controller.value,
                      child: Container(color: widget.color),
                    ),
                  ),
                  SizedBox(
                    height: 48,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          widget.icon,
                          size: 20,
                          color: _controller.value > 0.45 ? Colors.white : widget.color,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          widget.label,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: _controller.value > 0.45 ? Colors.white : widget.color,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 10. BUTTON TO PROGRESS
// ─────────────────────────────────────────────────────────────────────────────
enum ProgressButtonState { idle, loading, success, error }

class ProgressActionButton extends StatelessWidget {
  final String label;
  final ProgressButtonState state;
  final VoidCallback? onPressed;
  final Color? color;
  final double height;

  const ProgressActionButton({
    super.key,
    required this.label,
    required this.state,
    this.onPressed,
    this.color,
    this.height = 48,
  });

  @override
  Widget build(BuildContext context) {
    final baseColor = color ?? Theme.of(context).colorScheme.primary;
    final bgColor = switch (state) {
      ProgressButtonState.success => const Color(0xFF16A34A),
      ProgressButtonState.error => const Color(0xFFDC2626),
      _ => baseColor,
    };

    final isCompact = state != ProgressButtonState.idle;

    return Center(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        width: isCompact ? height : 260,
        height: height,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(isCompact ? height / 2 : 12),
          boxShadow: [
            BoxShadow(
              color: bgColor.withValues(alpha: 0.28),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(isCompact ? height / 2 : 12),
            onTap: state == ProgressButtonState.idle
                ? () {
                    HapticDetents.light();
                    onPressed?.call();
                  }
                : null,
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: switch (state) {
                  ProgressButtonState.loading => const SizedBox(
                      key: ValueKey('loading'),
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    ),
                  ProgressButtonState.success => const Icon(
                      Icons.check_rounded,
                      key: ValueKey('success'),
                      color: Colors.white,
                      size: 24,
                    ),
                  ProgressButtonState.error => const Icon(
                      Icons.close_rounded,
                      key: ValueKey('error'),
                      color: Colors.white,
                      size: 24,
                    ),
                  ProgressButtonState.idle => Text(
                      label,
                      key: const ValueKey('idle'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
