import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/design_tokens.dart';
import '../theme/liquid_glass_theme.dart';

/// Root scaffold providing the Deep Black / Frosted White canvas, ambient
/// Blue/Pink/Orange glow, and selective `BackdropFilter` blur on the top bar.
class AmbientGlassScaffold extends StatelessWidget {
  const AmbientGlassScaffold({
    super.key,
    this.title,
    this.actions = const [],
    required this.body,
    this.floatingActionButton,
    this.enableHeaderBlur = true,
  });

  final String? title;
  final List<Widget> actions;
  final Widget body;
  final Widget? floatingActionButton;
  final bool enableHeaderBlur;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final useBlur = enableHeaderBlur && !reduceMotion;

    return Scaffold(
      backgroundColor: glass.canvasColor,
      extendBodyBehindAppBar: title != null,
      appBar: title == null
          ? null
          : PreferredSize(
              preferredSize: const Size.fromHeight(kToolbarHeight),
              child: _SelectiveGlassHeader(
                title: title!,
                actions: actions,
                useBlur: useBlur,
              ),
            ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(color: glass.canvasColor),
                child: Stack(
                  children: [
                    Positioned(
                      top: -120,
                      left: -90,
                      child: _AmbientGlowOrb(
                        color: glass.ambientBlueGlow,
                        diameter: 320,
                      ),
                    ),
                    Positioned(
                      top: 80,
                      right: -110,
                      child: _AmbientGlowOrb(
                        color: glass.ambientPinkGlow,
                        diameter: 280,
                      ),
                    ),
                    Positioned(
                      bottom: -140,
                      left: 40,
                      child: _AmbientGlowOrb(
                        color: glass.ambientOrangeGlow,
                        diameter: 300,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(child: body),
        ],
      ),
      floatingActionButton: floatingActionButton,
    );
  }
}

class _SelectiveGlassHeader extends StatelessWidget {
  const _SelectiveGlassHeader({
    required this.title,
    required this.actions,
    required this.useBlur,
  });

  final String title;
  final List<Widget> actions;
  final bool useBlur;

  @override
  Widget build(BuildContext context) {
    final glass = context.glass;
    final bar = DecoratedBox(
      decoration: BoxDecoration(
        color: glass.headerGlassFill,
        border: Border(
          bottom: BorderSide(
            color: glass.headerBorderColor,
            width: AppSizes.glassBorderWidth,
          ),
        ),
      ),
      child: AppBar(
        title: Text(title),
        actions: actions,
        backgroundColor: Colors.transparent,
      ),
    );

    if (!useBlur) return bar;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: AppSizes.headerBlurSigma,
          sigmaY: AppSizes.headerBlurSigma,
        ),
        child: bar,
      ),
    );
  }
}

class _AmbientGlowOrb extends StatelessWidget {
  const _AmbientGlowOrb({required this.color, required this.diameter});

  final Color color;
  final double diameter;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, color.withValues(alpha: 0.0)]),
      ),
    );
  }
}
