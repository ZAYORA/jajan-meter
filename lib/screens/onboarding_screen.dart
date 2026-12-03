import 'package:flutter/material.dart';

import '../vaka_ui/jajan_theme.dart';
import '../vaka_ui/widgets/wallet_mascot.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onFinished, this.onSkip});

  final VoidCallback onFinished;
  final VoidCallback? onSkip;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  int _index = 0;

  static const Color _biruUtama = Color(0xFF1D5EF5);
  static const Color _navy = Color(0xFF162436);

  static const _slides = [
    _OnboardingSlide(
      title: 'Catat Jajan Mudah',
      description:
          'Cukup 3 ketukan untuk mencatat pengeluaran harianmu dengan cepat.',
      icon: Icons.receipt_long_rounded,
      accent: Color(0xFF1D5EF5),
      useMascot: true,
    ),
    _OnboardingSlide(
      title: 'Jangan Sampai Boros',
      description: 'Atur jatah harianmu dan pantau sisa anggaran sebelum melebihi batas.',
      icon: Icons.track_changes_rounded,
      accent: JajanColors.green,
      useMascot: false,
    ),
    _OnboardingSlide(
      title: 'Kumpulkan Streak!',
      description:
          'Buka aplikasi tiap hari, jaga jatahmu, dan raih lencana hemat.',
      icon: Icons.emoji_events_rounded,
      accent: JajanColors.gold,
      useMascot: false,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _next() {
    if (_index < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
      );
    } else {
      widget.onFinished();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _index == _slides.length - 1;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: _biruUtama,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.speed_rounded,
                          color: Color(0xFFFFD43B),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 8),
                      RichText(
                        text: const TextSpan(
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                          children: [
                            TextSpan(
                              text: 'Jajan ',
                              style: TextStyle(color: _biruUtama),
                            ),
                            TextSpan(
                              text: 'Meter',
                              style: TextStyle(color: _navy),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  TextButton(
                    onPressed: widget.onSkip ?? widget.onFinished,
                    child: const Text(
                      'Lewati',
                      style: TextStyle(
                        color: _biruUtama,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _slides.length,
                onPageChanged: (value) => setState(() => _index = value),
                itemBuilder: (context, i) {
                  final slide = _slides[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: double.infinity,
                          constraints: const BoxConstraints(maxWidth: 320),
                          height: 270,
                          decoration: BoxDecoration(
                            color: const Color(0xFFEAF0FA),
                            borderRadius: BorderRadius.circular(28),
                          ),
                          child: Center(
                            child: slide.useMascot
                                ? const WalletMascot(size: 136)
                                : Container(
                                    width: 124,
                                    height: 124,
                                    decoration: BoxDecoration(
                                      color: slide.accent.withValues(
                                        alpha: 0.16,
                                      ),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      slide.icon,
                                      size: 64,
                                      color: slide.accent,
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 32),
                        Text(
                          slide.title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: _navy,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          slide.description,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF64748B),
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_slides.length, (i) {
                final active = i == _index;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: active ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: active ? _biruUtama : const Color(0xFFD5DCE6),
                    borderRadius: BorderRadius.circular(8),
                  ),
                );
              }),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _next,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _biruUtama,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (!isLast) ...[
                          const Icon(Icons.arrow_forward, size: 18),
                          const SizedBox(width: 8),
                        ],
                        Text(
                          isLast ? 'Mulai Daftar' : 'Lanjut',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (isLast) ...[
                          const SizedBox(width: 8),
                          const Icon(Icons.arrow_forward, size: 18),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.title,
    required this.description,
    required this.icon,
    required this.accent,
    required this.useMascot,
  });

  final String title;
  final String description;
  final IconData icon;
  final Color accent;
  final bool useMascot;
}
