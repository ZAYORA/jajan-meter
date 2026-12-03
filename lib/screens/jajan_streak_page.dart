import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/lencana.dart';
import '../providers/jajan_provider.dart';
import '../vaka_ui/formatters.dart';
import '../vaka_ui/jajan_theme.dart';
import '../vaka_ui/widgets/jajan_surface.dart';
import 'jajan_shared.dart';

class JajanStreakPage extends StatelessWidget {
  const JajanStreakPage({super.key, required this.onTarget});

  final VoidCallback onTarget;

  IconData _ikonLencana(String namaIkon) => switch (namaIkon) {
    'local_fire_department' => Icons.local_fire_department_rounded,
    'workspace_premium' => Icons.workspace_premium_rounded,
    'emoji_events' => Icons.emoji_events_rounded,
    'military_tech' => Icons.military_tech_rounded,
    _ => Icons.stars_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final p = context.watch<JajanProvider>();
    final streak = p.currentStreak;
    final best = p.bestStreak;
    final menyala = p.streakMenyala;
    final nextBadge = p.lencanaBerikutnya;

    return JajanPage(
      title: 'Streak & Lencana',
      subtitle: 'Buka aplikasi tiap hari & jaga jatah harianmu agar streak terus menyala.',
      child: !p.hasData || !p.hasProfile
          ? const DataWaiting()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _StreakHeroCard(
                  hasBudget: p.hasBudget,
                  streak: streak,
                  best: best,
                  menyala: menyala,
                  sisaJatah: p.sisaJatah,
                  onTarget: onTarget,
                ),
                if (p.hasBudget && nextBadge != null) ...[
                  const SizedBox(height: 20),
                  _NextBadgeProgress(streak: streak, nextBadge: nextBadge),
                ],
                const SizedBox(height: 24),
                Text(
                  'Koleksi Lencana',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth >= 640;
                    final cards = [
                      for (final lencana in p.daftarLencana)
                        _BadgeCard(
                          lencana: lencana,
                          unlocked: p.lencanaTerbuka(lencana.id),
                          unlockedAt: p.tanggalLencanaDiperoleh(lencana.id),
                          icon: _ikonLencana(lencana.ikon),
                        ),
                    ];
                    if (!wide) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final c in cards) ...[
                            c,
                            const SizedBox(height: 12),
                          ],
                        ],
                      );
                    }
                    return Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: [
                        for (final c in cards)
                          SizedBox(
                            width: (constraints.maxWidth - 16) / 2,
                            child: c,
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
    );
  }
}

class _StreakHeroCard extends StatelessWidget {
  const _StreakHeroCard({
    required this.hasBudget,
    required this.streak,
    required this.best,
    required this.menyala,
    required this.sisaJatah,
    required this.onTarget,
  });

  final bool hasBudget;
  final int streak;
  final int best;
  final bool menyala;
  final int sisaJatah;
  final VoidCallback onTarget;

  @override
  Widget build(BuildContext context) {
    final accent = !hasBudget
        ? JajanColors.blue
        : menyala
        ? const Color(0xFFFF8A00)
        : JajanColors.danger;

    return JajanSurface(
      color: menyala ? JajanColors.paleYellow : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Icon(
                  menyala
                      ? Icons.local_fire_department_rounded
                      : Icons.local_fire_department_outlined,
                  size: 40,
                  color: accent,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      !hasBudget
                          ? 'Jatah belum diatur'
                          : menyala
                          ? '$streak Hari Streak Menyala'
                          : 'Streak Padam (0 Hari)',
                      key: const ValueKey('streak_status_title'),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: menyala ? JajanColors.ink : null,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      !hasBudget
                          ? 'Atur jatah harian dulu untuk mulai menghitung streak hemat.'
                          : menyala
                          ? 'Pengeluaran hari ini masih aman (${formatRupiah(sisaJatah)} tersisa).'
                          : 'Jatah hari ini terlampaui. Jaga jatahmu besok agar streak menyala ke 1 lagi!',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: menyala
                            ? JajanColors.ink.withValues(alpha: 0.78)
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: context.cardColor,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: context.lineColor),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.emoji_events_outlined,
                        color: JajanColors.gold,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Rekor terbaik: $best hari',
                          key: const ValueKey('best_streak_text'),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (!hasBudget) ...[
                const SizedBox(width: 12),
                JajanActionButton(label: 'Atur jatah', onPressed: onTarget),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _NextBadgeProgress extends StatelessWidget {
  const _NextBadgeProgress({required this.streak, required this.nextBadge});

  final int streak;
  final Lencana nextBadge;

  @override
  Widget build(BuildContext context) {
    final progress = nextBadge.syarat <= 0
        ? 0.0
        : (streak / nextBadge.syarat).clamp(0.0, 1.0);
    return JajanSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Target berikutnya: ${nextBadge.nama}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              Text(
                '$streak / ${nextBadge.syarat} hari',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 12,
              color: JajanColors.green,
              backgroundColor: context.lineColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _BadgeCard extends StatelessWidget {
  const _BadgeCard({
    required this.lencana,
    required this.unlocked,
    required this.unlockedAt,
    required this.icon,
  });

  final Lencana lencana;
  final bool unlocked;
  final DateTime? unlockedAt;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return JajanSurface(
      color: unlocked ? context.softBlue : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: unlocked
                  ? JajanColors.gold.withValues(alpha: 0.22)
                  : context.lineColor.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              unlocked ? icon : Icons.lock_outline_rounded,
              color: unlocked ? JajanColors.gold : context.mutedColor,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        lencana.nama,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    if (unlocked)
                      const Icon(
                        Icons.verified_rounded,
                        color: JajanColors.green,
                        size: 20,
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  lencana.deskripsi,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                Text(
                  unlocked
                      ? unlockedAt != null
                            ? 'Diperoleh ${formatTanggal(unlockedAt!)}'
                            : 'Terbuka · ${lencana.syarat} hari streak'
                      : 'Syarat: ${lencana.syarat} hari streak',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: unlocked ? JajanColors.green : context.mutedColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
