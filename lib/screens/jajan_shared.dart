import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/jajan.dart';
import '../providers/jajan_category.dart';
import '../providers/jajan_provider.dart';
import '../vaka_ui/formatters.dart';
import '../vaka_ui/jajan_theme.dart';
import '../vaka_ui/widgets/jajan_surface.dart';
import '../vaka_ui/widgets/jajan_tile.dart';

String judulJajan(Jajan value) => value.catatan?.trim().isNotEmpty == true
    ? value.catatan!.trim().split('\n').first
    : value.kategori;

class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.value, required this.onTap});
  final Jajan value;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => JajanTile(
    key: ValueKey('transaction_${value.id}'),
    title: judulJajan(value),
    nominal: value.nominal,
    kategori: kelompokKategori(value.kategori),
    kategoriLabel: value.kategori,
    tanggal: value.tanggal,
    onTap: onTap,
  );
}

class JajanPage extends StatelessWidget {
  const JajanPage({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.onBack,
    this.actions = const [],
  });
  final String title;
  final String? subtitle;
  final Widget child;
  final VoidCallback? onBack;
  final List<Widget> actions;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
    child: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (onBack != null) ...[
                  IconButton.outlined(
                    tooltip: 'Kembali',
                    onPressed: onBack,
                    icon: const Icon(Icons.arrow_back),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.headlineLarge,
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          subtitle!,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
                ...actions,
              ],
            ),
            const SizedBox(height: 24),
            child,
            const SizedBox(height: 40),
          ],
        ),
      ),
    ),
  );
}

/// Satu banner untuk semua layar; data lama tetap jelas jika stream error.
class JajanDataNotice extends StatelessWidget {
  const JajanDataNotice({super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.watch<JajanProvider>();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (p.isLoading) const LinearProgressIndicator(minHeight: 3),
        if (p.error != null)
          Container(
            color: Theme.of(context).colorScheme.errorContainer,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(p.error!, style: const TextStyle(fontSize: 12)),
                ),
                TextButton(
                  onPressed: p.isLoading ? null : p.cobaLagi,
                  child: const Text('Coba lagi'),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class EmptyJajan extends StatelessWidget {
  const EmptyJajan({
    super.key,
    required this.title,
    required this.message,
    this.action,
    this.actionLabel = 'Tambah Jajan',
  });
  final String title;
  final String message;
  final VoidCallback? action;
  final String actionLabel;
  @override
  Widget build(BuildContext context) => JajanSurface(
    child: SizedBox(
      width: double.infinity,
      child: Column(
        children: [
          const Icon(
            Icons.receipt_long_outlined,
            size: 48,
            color: JajanColors.blue,
          ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center),
          if (action != null) ...[
            const SizedBox(height: 16),
            JajanActionButton(label: actionLabel, onPressed: action),
          ],
        ],
      ),
    ),
  );
}

class DataWaiting extends StatelessWidget {
  const DataWaiting({super.key});
  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(24),
    child: Text(
      'Data akun belum tersedia. Tunggu proses muat atau gunakan Coba lagi.',
    ),
  );
}

/// Dialog pemilih minggu yang hanya menampilkan daftar rentang Senin – Minggu.
Future<DateTime?> pilihMingguDialog(
  BuildContext context, {
  required DateTime initialDate,
}) {
  var bulanTampil = DateTime(initialDate.year, initialDate.month, 1);
  final selectedMonday = DateTime(
    initialDate.year,
    initialDate.month,
    initialDate.day - (initialDate.weekday - 1),
  );

  List<DateTime> daftarSeninDiBulan(DateTime bulan) {
    final firstDay = DateTime(bulan.year, bulan.month, 1);
    final lastDay = DateTime(bulan.year, bulan.month + 1, 0);
    var senin = DateTime(
      firstDay.year,
      firstDay.month,
      firstDay.day - (firstDay.weekday - 1),
    );
    final list = <DateTime>[];
    while (!senin.isAfter(lastDay)) {
      list.add(senin);
      senin = DateTime(senin.year, senin.month, senin.day + 7);
    }
    return list;
  }

  const namaBulan = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  return showDialog<DateTime>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (ctx, setState) {
        final weeks = daftarSeninDiBulan(bulanTampil);
        return AlertDialog(
          title: const Text('Pilih Minggu (Senin – Minggu)'),
          content: SizedBox(
            width: 340,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      tooltip: 'Bulan sebelumnya',
                      onPressed: () => setState(
                        () => bulanTampil = DateTime(
                          bulanTampil.year,
                          bulanTampil.month - 1,
                          1,
                        ),
                      ),
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Text(
                      '${namaBulan[bulanTampil.month - 1]} ${bulanTampil.year}',
                      style: Theme.of(ctx).textTheme.titleMedium,
                    ),
                    IconButton(
                      tooltip: 'Bulan berikutnya',
                      onPressed: () => setState(
                        () => bulanTampil = DateTime(
                          bulanTampil.year,
                          bulanTampil.month + 1,
                          1,
                        ),
                      ),
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Daftar minggu bisa 5–6 baris. Tanpa Flexible + scroll, isi
                // dialog melebihi tinggi layar dan bagian bawahnya terpotong.
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < weeks.length; i++)
                          _BarisMinggu(
                            nomor: i + 1,
                            senin: weeks[i],
                            terpilih: weeks[i] == selectedMonday,
                            onTap: () =>
                                Navigator.pop(dialogContext, weeks[i]),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
          ],
        );
      },
    ),
  );
}

class _BarisMinggu extends StatelessWidget {
  const _BarisMinggu({
    required this.nomor,
    required this.senin,
    required this.terpilih,
    required this.onTap,
  });

  final int nomor;
  final DateTime senin;
  final bool terpilih;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final minggu = DateTime(senin.year, senin.month, senin.day + 6);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: ListTile(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: terpilih ? JajanColors.blue : context.lineColor,
            width: terpilih ? 2 : 1,
          ),
        ),
        tileColor: terpilih ? context.softBlue : null,
        leading: Icon(
          Icons.date_range_outlined,
          color: terpilih ? JajanColors.blue : context.mutedColor,
        ),
        title: Text(
          'Minggu ke-$nomor',
          style: TextStyle(
            fontWeight: terpilih ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
        subtitle: Text(
          'Sen, ${formatTanggal(senin)} – Min, ${formatTanggal(minggu)}',
          style: const TextStyle(fontSize: 12),
        ),
        onTap: onTap,
      ),
    );
  }
}

/// Dialog pemilih Bulan dan Tahun saja (tanpa kalender tanggal).
Future<DateTime?> pilihBulanTahunDialog(
  BuildContext context, {
  required DateTime initialDate,
}) {
  var tahun = initialDate.year;
  const bulanSingkat = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  return showDialog<DateTime>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        title: const Text('Pilih Bulan & Tahun'),
        content: SizedBox(
          width: 320,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    tooltip: 'Tahun sebelumnya',
                    onPressed: () => setState(() => tahun--),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Text(
                    '$tahun',
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                  IconButton(
                    tooltip: 'Tahun berikutnya',
                    onPressed: () => setState(() => tahun++),
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 3,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 2.1,
                children: List.generate(12, (index) {
                  final bulan = index + 1;
                  final selected =
                      tahun == initialDate.year && bulan == initialDate.month;
                  return OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: selected ? JajanColors.blue : null,
                      foregroundColor: selected ? Colors.white : ctx.inkColor,
                      side: BorderSide(
                        color: selected ? JajanColors.blue : ctx.lineColor,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: EdgeInsets.zero,
                    ),
                    onPressed: () => Navigator.pop(
                      dialogContext,
                      DateTime(tahun, bulan, 1),
                    ),
                    child: Text(
                      bulanSingkat[index],
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
        ],
      ),
    ),
  );
}

/// Dialog pemilih Tahun saja untuk rekap tahunan.
Future<int?> pilihTahunDialog(
  BuildContext context, {
  required int initialYear,
}) {
  final years = List.generate(11, (i) => initialYear - 5 + i);
  return showDialog<int>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Pilih Tahun'),
      content: SizedBox(
        width: 280,
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            for (final y in years)
              ChoiceChip(
                label: Text('$y'),
                selected: y == initialYear,
                selectedColor: JajanColors.blue,
                onSelected: (_) => Navigator.pop(dialogContext, y),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Batal'),
        ),
      ],
    ),
  );
}
