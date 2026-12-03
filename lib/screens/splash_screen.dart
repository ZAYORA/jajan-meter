import 'dart:math' as math;

import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _coinDrop;
  late final Animation<double> _walletBounce;
  late final Animation<double> _textFade;
  late final Animation<Offset> _textSlide;

  static const Color _biruUtama = Color(0xFF1D5EF5);
  static const Color _kuningAksen = Color(0xFFFFD43B);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..forward();

    _coinDrop = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.05, 0.58, curve: Curves.easeInCubic),
    );

    _walletBounce = TweenSequence<double>([
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 52),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.0,
          end: 0.90,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 10,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 0.90,
          end: 1.06,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 14,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.06,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 24,
      ),
    ]).animate(_controller);

    _textFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.35, 0.85, curve: Curves.easeOut),
    );

    _textSlide = Tween<Offset>(begin: const Offset(0, 0.25), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.35, 0.85, curve: Curves.easeOutCubic),
          ),
        );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _biruUtama,
      body: SafeArea(
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 340,
              height: 340,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.08),
                  width: 1.5,
                ),
              ),
            ),
            Container(
              width: 245,
              height: 245,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.10),
                  width: 1.5,
                ),
              ),
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedBuilder(
                      animation: _controller,
                      builder: (context, _) {
                        return SizedBox(
                          width: 170,
                          height: 170,
                          child: CustomPaint(
                            painter: _CoinIntoWalletPainter(
                              coinProgress: _coinDrop.value,
                              walletScaleY: _walletBounce.value,
                              sparkleProgress: _controller.value,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 14),
                    FadeTransition(
                      opacity: _textFade,
                      child: SlideTransition(
                        position: _textSlide,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            RichText(
                              text: const TextSpan(
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 32,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.6,
                                ),
                                children: [
                                  TextSpan(
                                    text: 'Jajan ',
                                    style: TextStyle(color: Colors.white),
                                  ),
                                  TextSpan(
                                    text: 'Meter',
                                    style: TextStyle(color: _kuningAksen),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Jajan sadar, dompet aman.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.92),
                                fontSize: 15,
                                letterSpacing: 0.4,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 28,
              child: Text(
                'Versi 1.0',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.72),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CoinIntoWalletPainter extends CustomPainter {
  const _CoinIntoWalletPainter({
    required this.coinProgress,
    required this.walletScaleY,
    required this.sparkleProgress,
  });

  final double coinProgress;
  final double walletScaleY;
  final double sparkleProgress;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final walletW = 108.0;
    final walletH = 80.0 * walletScaleY;
    final walletBottom = size.height - 20;
    final walletTop = walletBottom - walletH;
    final walletLeft = cx - walletW / 2;

    // Soft glow circle behind wallet
    final bgPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.14)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(cx, size.height * 0.56), 68, bgPaint);

    // Back flap / inner slot of wallet
    final slotBackRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(walletLeft + 6, walletTop - 6, walletW - 12, 22),
      const Radius.circular(10),
    );
    canvas.drawRRect(slotBackRect, Paint()..color = const Color(0xFF0E3AB0));

    // Animated coin dropping into the wallet slot
    // Starts at y = 26, drops down to walletTop + 14 (hidden behind front body once inside)
    final coinStartY = 24.0;
    final coinEndY = walletTop + 16.0;
    final coinY = coinStartY + (coinEndY - coinStartY) * coinProgress;
    final coinOpacity = coinProgress < 0.85
        ? 1.0
        : (1.0 - (coinProgress - 0.85) / 0.15).clamp(0.0, 1.0);
    final coinRadius = 17.0;

    if (coinOpacity > 0) {
      final coinCenter = Offset(cx, coinY);
      final tilt = math.sin(coinProgress * math.pi * 2) * 0.12;
      canvas.save();
      canvas.translate(coinCenter.dx, coinCenter.dy);
      canvas.rotate(tilt);

      // Outer gold rim
      canvas.drawCircle(
        Offset.zero,
        coinRadius,
        Paint()..color = const Color(0xFFF59E0B).withValues(alpha: coinOpacity),
      );
      // Inner bright gold face
      canvas.drawCircle(
        Offset.zero,
        coinRadius - 3.5,
        Paint()..color = const Color(0xFFFFD43B).withValues(alpha: coinOpacity),
      );
      // Shine arc
      canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: coinRadius - 6),
        -2.5,
        1.4,
        false,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.7 * coinOpacity)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round,
      );
      canvas.restore();
    }

    // Front body of wallet (covers the coin as it enters!)
    final walletRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(walletLeft, walletTop, walletW, walletH),
      const Radius.circular(20),
    );
    canvas.drawRRect(walletRect, Paint()..color = const Color(0xFF38BDF8));

    // Subtle top rim highlight on wallet
    canvas.drawLine(
      Offset(walletLeft + 16, walletTop + 4),
      Offset(walletLeft + walletW - 16, walletTop + 4),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.45)
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );

    // Cute wallet face (eyes & smile)
    final eyePaint = Paint()..color = const Color(0xFF0F172A);
    canvas.drawCircle(
      Offset(cx - 16, walletTop + walletH * 0.46),
      4.2,
      eyePaint,
    );
    canvas.drawCircle(
      Offset(cx + 10, walletTop + walletH * 0.46),
      4.2,
      eyePaint,
    );
    // Eye highlights
    final eyeHighlight = Paint()..color = Colors.white;
    canvas.drawCircle(
      Offset(cx - 17.5, walletTop + walletH * 0.46 - 1.5),
      1.5,
      eyeHighlight,
    );
    canvas.drawCircle(
      Offset(cx + 8.5, walletTop + walletH * 0.46 - 1.5),
      1.5,
      eyeHighlight,
    );
    // Smile
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(cx - 3, walletTop + walletH * 0.56),
        width: 16,
        height: 12,
      ),
      0.15,
      math.pi - 0.3,
      false,
      Paint()
        ..color = const Color(0xFF0F172A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round,
    );

    // Yellow wallet clasp on the right
    final claspRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        walletLeft + walletW - 22,
        walletTop + walletH * 0.32,
        28,
        26 * walletScaleY,
      ),
      const Radius.circular(10),
    );
    canvas.drawRRect(claspRect, Paint()..color = const Color(0xFFFFD43B));
    canvas.drawCircle(
      Offset(
        walletLeft + walletW - 8,
        walletTop + walletH * 0.32 + 13 * walletScaleY,
      ),
      4,
      Paint()..color = const Color(0xFF1D5EF5),
    );

    // Sparkles after coin enters (0.55 -> 0.95)
    if (sparkleProgress > 0.55) {
      final t = ((sparkleProgress - 0.55) / 0.4).clamp(0.0, 1.0);
      final alpha = (1.0 - t).clamp(0.0, 1.0);
      final spread = 12.0 * t;
      final starPaint = Paint()
        ..color = const Color(0xFFFFD43B).withValues(alpha: alpha);

      _drawStar(
        canvas,
        Offset(cx - 48 - spread, walletTop - 6 - spread),
        6,
        starPaint,
      );
      _drawStar(
        canvas,
        Offset(cx + 50 + spread, walletTop - 10 - spread),
        5,
        starPaint,
      );
      _drawStar(
        canvas,
        Offset(cx + 42 + spread, walletBottom - 8),
        4.5,
        starPaint,
      );
    }
  }

  void _drawStar(Canvas canvas, Offset center, double r, Paint paint) {
    final path = Path()
      ..moveTo(center.dx, center.dy - r)
      ..lineTo(center.dx + r * 0.3, center.dy - r * 0.3)
      ..lineTo(center.dx + r, center.dy)
      ..lineTo(center.dx + r * 0.3, center.dy + r * 0.3)
      ..lineTo(center.dx, center.dy + r)
      ..lineTo(center.dx - r * 0.3, center.dy + r * 0.3)
      ..lineTo(center.dx - r, center.dy)
      ..lineTo(center.dx - r * 0.3, center.dy - r * 0.3)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CoinIntoWalletPainter oldDelegate) {
    return oldDelegate.coinProgress != coinProgress ||
        oldDelegate.walletScaleY != walletScaleY ||
        oldDelegate.sparkleProgress != sparkleProgress;
  }
}
