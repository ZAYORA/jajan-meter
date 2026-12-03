import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/jajan.dart';
import '../providers/jajan_provider.dart';
import '../services/rekap_repository.dart';
import '../utils/calculator.dart';
import '../vaka_ui/formatters.dart';
import '../vaka_ui/jajan_theme.dart';
import '../vaka_ui/widgets/jajan_surface.dart';
import 'jajan_shared.dart';

class JajanStatisticsPage extends StatefulWidget {
  const JajanStatisticsPage({super.key, required this.onHistory});

  final VoidCallback onHistory;

  @override
  State<JajanStatisticsPage> createState() => _JajanStatisticsPageState();
}

class _JajanStatisticsPageState extends State<JajanStatisticsPage> {
  final _rekap = RekapRepository();
  String _periode = 'Mingguan';
  DateTime _tanggal = DateTime.now();

  static const _chartColors = [
    JajanColors.blue,
    JajanColors.green,
    JajanColors.yellow,
    JajanColors.danger,
    Color(0xFF8B5CF6),
    Color(0xFF14B8A6),
    Color(0xFFF97316),
    Color(0xFFEC4899),
  ];

  String _labelPeriode() {
    switch (_periode) {
      case 'Harian':
        return formatTanggal(_tanggal, denganHari: true);
      case 'Mingguan':
        final senin = DateTime(
          _tanggal.year,
          _tanggal.month,
          _tanggal.day - (_tanggal.weekday - 1),
        );
        final minggu = DateTime(senin.year, senin.month, senin.day + 6);
        return 'Sen, ${formatTanggal(senin)} – Min, ${formatTanggal(minggu)}';
      case 'Bulanan':
        return DateFormat('MMMM yyyy', 'id_ID').format(_tanggal);
      case 'Tahunan':
        return 'Tahun ${_tanggal.year}';
      default:
        return '';
    }
  }

  Future<void> _pilihPeriodeTanggal() async {
    switch (_periode) {
      case 'Harian':
        final picked = await showDatePicker(
          context: context,
          initialDate: _tanggal,
          firstDate: DateTime(2020),
          lastDate: DateTime(2100),
        );
        if (picked != null && mounted) setState(() => _tanggal = picked);
      case 'Mingguan':
        final picked = await pilihMingguDialog(context, initialDate: _tanggal);
        if (picked != null && mounted) setState(() => _tanggal = picked);
      case 'Bulanan':
        final picked = await pilihBulanTahunDialog(
          context,
          initialDate: _tanggal,
        );
        if (picked != null && mounted) setState(() => _tanggal = picked);
      case 'Tahunan':
        final picked = await pilihTahunDialog(
          context,
          initialYear: _tanggal.year,
        );
        if (picked != null && mounted) {
          setState(() => _tanggal = DateTime(picked, _tanggal.month, 1));
        }
    }
  }

  List<_BarPoint> _buildBarPoints(HasilRekap hasil) {
    if (_periode == 'Mingguan') {
      final senin = DateTime(
        _tanggal.year,
        _tanggal.month,
        _tanggal.day - (_tanggal.weekday - 1),
      );
      const labels = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
      final totals = List<int>.filled(7, 0);
      for (final j in hasil.daftarTransaksi) {
        final d = j.tanggal.toLocal();
        final idx = DateTime(d.year, d.month, d.day).difference(senin).inDays;
        if (idx >= 0 && idx < 7) {
          totals[idx] += j.nominal;
        }
      }
      return List.generate(7, (i) => _BarPoint(labels[i], totals[i]));
    }

    if (_periode == 'Bulanan') {
      final lastDay = DateTime(_tanggal.year, _tanggal.month + 1, 0).day;
      final weekCount = ((lastDay - 1) ~/ 7) + 1;
      final totals = List<int>.filled(weekCount, 0);
      for (final j in hasil.daftarTransaksi) {
        final idx = (j.tanggal.toLocal().day - 1) ~/ 7;
        if (idx >= 0 && idx < weekCount) {
          totals[idx] += j.nominal;
        }
      }
      return List.generate(weekCount, (i) => _BarPoint('M${i + 1}', totals[i]));
    }

    if (_periode == 'Tahunan') {
      const months = [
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
      return List.generate(
        12,
        (i) => _BarPoint(months[i], hasil.pengeluaranPerBulan[i]),
      );
    }

    return const [];
  }

  Map<String, dynamic>? _rekapMingguan(List<Jajan> transaksi) {
    if (_periode != 'Mingguan') return null;
    const hariNama = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    final rows = transaksi
        .map(
          (j) => {
            'nominal': j.nominal,
            'hari': hariNama[j.tanggal.toLocal().weekday - 1],
            'kategori': j.kategori,
            'alasan': j.alasan,
          },
        )
        .toList();
    return JajanCalculator.hitungRekapMingguan(rows);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<JajanProvider>();

    if (!p.hasData) {
      return const JajanPage(
        title: 'Statistik',
        subtitle: 'Pahami pola pengeluaranmu dari waktu ke waktu.',
        child: DataWaiting(),
      );
    }

    final hasil = _rekap.hitungRekap(
      transaksi: p.daftarJajan
          .map(
            (j) => Jajan(
              id: j.id,
              nominal: j.nominal,
              kategori: j.kategori,
              kategoriId: j.kategoriId,
              alasan: j.alasan,
              tanggal: j.tanggal.toLocal(),
              catatan: j.catatan,
            ),
          )
          .toList(),
      periode: _periode,
      tanggal: _tanggal,
    );

    final kategoriEntries = hasil.pengeluaranPerKategori.entries.toList();
    final barPoints = _buildBarPoints(hasil);
    final rekapMinggu = _rekapMingguan(hasil.daftarTransaksi);

    return JajanPage(
      title: 'Statistik',
      subtitle: 'Pahami pola pengeluaranmu dari waktu ke waktu.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final period in const [
                'Harian',
                'Mingguan',
                'Bulanan',
                'Tahunan',
              ])
                ChoiceChip(
                  key: ValueKey('stat_period_${period.toLowerCase()}'),
                  label: Text(period),
                  selected: _periode == period,
                  selectedColor: JajanColors.blue,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _periode = period),
                ),
              OutlinedButton.icon(
                key: const ValueKey('stat_date_picker'),
                onPressed: _pilihPeriodeTanggal,
                icon: const Icon(Icons.calendar_month_outlined, size: 18),
                label: Text(_labelPeriode()),
              ),
              TextButton(
                onPressed: () => setState(() => _tanggal = p.hariIni),
                child: const Text('Ke hari ini'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          JajanSurface(
            color: context.softBlue,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total Pengeluaran $_periode',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 4),
                Text(
                  formatRupiah(hasil.totalPengeluaran),
                  key: const ValueKey('stat_total'),
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  '${hasil.jumlahTransaksi} transaksi'
                  '${hasil.rataRataBulanan != null ? ' · Rata-rata ${formatRupiah(hasil.rataRataBulanan!.round())}/bulan' : ''}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          if (rekapMinggu != null && hasil.daftarTransaksi.isNotEmpty) ...[
            const SizedBox(height: 16),
            JajanSurface(
              child: Wrap(
                spacing: 20,
                runSpacing: 12,
                children: [
                  _HighlightItem(
                    label: 'Hari terboros',
                    value: '${rekapMinggu['hariTerboros']}',
                    color: JajanColors.danger,
                  ),
                  _HighlightItem(
                    label: 'Kategori terbanyak',
                    value: '${rekapMinggu['kategoriTerbanyak']}',
                    color: JajanColors.blue,
                  ),
                  _HighlightItem(
                    label: 'Alasan terbanyak',
                    value: '${rekapMinggu['alasanTerbanyak']}',
                    color: JajanColors.green,
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 20),
          if (hasil.daftarTransaksi.isEmpty)
            EmptyJajan(
              title: 'Belum ada pengeluaran pada periode ini',
              message:
                  'Coba pilih periode lain atau lihat semua catatanmu di Riwayat.',
              action: widget.onHistory,
              actionLabel: 'Buka Riwayat',
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 720;
                final barSection = barPoints.isEmpty
                    ? null
                    : JajanSurface(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _periode == 'Mingguan'
                                  ? 'Pengeluaran Senin – Minggu'
                                  : _periode == 'Bulanan'
                                  ? 'Pengeluaran per Minggu'
                                  : 'Pengeluaran per Bulan',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              height: 210,
                              child: _SpendingBarChart(points: barPoints),
                            ),
                          ],
                        ),
                      );

                final pieSection = JajanSurface(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Distribusi Kategori',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 210,
                        child: PieChart(
                          PieChartData(
                            sectionsSpace: 3,
                            centerSpaceRadius: 36,
                            sections: List.generate(kategoriEntries.length, (
                              index,
                            ) {
                              final item = kategoriEntries[index];
                              final pct = hasil.totalPengeluaran == 0
                                  ? 0.0
                                  : (item.value / hasil.totalPengeluaran) * 100;
                              return PieChartSectionData(
                                value: item.value.toDouble(),
                                color:
                                    _chartColors[index % _chartColors.length],
                                title: pct >= 7
                                    ? '${pct.toStringAsFixed(0)}%'
                                    : '',
                                radius: 66,
                                titleStyle: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              );
                            }),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      for (var i = 0; i < kategoriEntries.length; i++) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: _chartColors[i % _chartColors.length],
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  kategoriEntries[i].key,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Text(
                                '${hasil.totalPengeluaran == 0 ? 0 : ((kategoriEntries[i].value / hasil.totalPengeluaran) * 100).round()}% · ${formatRupiah(kategoriEntries[i].value)}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                );

                if (wide && barSection != null) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: barSection),
                      const SizedBox(width: 20),
                      Expanded(child: pieSection),
                    ],
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (barSection != null) ...[
                      barSection,
                      const SizedBox(height: 16),
                    ],
                    pieSection,
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}

class _HighlightItem extends StatelessWidget {
  const _HighlightItem({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(fontWeight: FontWeight.w700, color: color),
        ),
      ],
    );
  }
}

class _BarPoint {
  const _BarPoint(this.label, this.value);
  final String label;
  final int value;
}

class _SpendingBarChart extends StatelessWidget {
  const _SpendingBarChart({required this.points});

  final List<_BarPoint> points;

  @override
  Widget build(BuildContext context) {
    final maxVal = points.fold<int>(0, (m, p) => p.value > m ? p.value : m);
    final maxY = maxVal <= 0 ? 1000.0 : maxVal * 1.2;

    return BarChart(
      BarChartData(
        maxY: maxY,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) =>
              FlLine(color: context.lineColor, strokeWidth: 1),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (value, meta) {
                final i = value.toInt();
                if (i < 0 || i >= points.length) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    points[i].label,
                    style: TextStyle(fontSize: 10, color: context.mutedColor),
                  ),
                );
              },
            ),
          ),
        ),
        barGroups: List.generate(points.length, (i) {
          return BarChartGroupData(
            x: i,
            barRods: [
              BarChartRodData(
                toY: points[i].value.toDouble(),
                color: JajanColors.blue,
                width: points.length > 8 ? 12 : 18,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(6),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
