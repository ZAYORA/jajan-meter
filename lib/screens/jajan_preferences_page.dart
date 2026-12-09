import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/target_hemat.dart';
import '../providers/jajan_provider.dart';
import '../vaka_ui/formatters.dart';
import '../vaka_ui/foundation/widgets/jm_button.dart';
import '../vaka_ui/jajan_theme.dart';
import '../vaka_ui/widgets/budget_card.dart';
import '../vaka_ui/widgets/jajan_surface.dart';
import 'jajan_shared.dart';

/// Kontrol minimum untuk mencoba jatah/tema dari UserRepository.
/// Layar Target/Pengaturan lengkap tetap diserahkan ke Zara.
class JajanPreferencesPage extends StatelessWidget {
  const JajanPreferencesPage({
    super.key,
    this.targetOnly = false,
    this.onSignOut,
    required this.onBack,
  });
  final VoidCallback onBack;
  final bool targetOnly;
  final Future<void> Function()? onSignOut;
  @override
  Widget build(BuildContext context) {
    final p = context.watch<JajanProvider>();
    return JajanPage(
      title: targetOnly ? 'Target hemat' : 'Pengaturan',
      onBack: onBack,
      child: !p.hasProfile
          ? const DataWaiting()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!targetOnly) ...[
                  JajanSurface(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.namaPanggilan,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        const Text('Nama panggilan mengikuti profil akunmu.'),
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Mode gelap'),
                          value: p.themeMode == ThemeMode.dark,
                          onChanged: p.isSaving
                              ? null
                              : (value) async {
                                  final ok = await p.setTema(value);
                                  if (!ok && context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          p.actionError ??
                                              'Tema belum tersimpan.',
                                        ),
                                      ),
                                    );
                                  }
                                },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
                if (p.hasData) ...[
                  BudgetCard(
                    jatah: p.jatahHarian,
                    terpakai: p.totalHariIni,
                    sisa: p.sisaJatah,
                  ),
                  const SizedBox(height: 24),
                ],
                _BudgetEditor(initial: p.jatahHarian),
                if (targetOnly) ...[
                  const SizedBox(height: 24),
                  const _TargetHematSection(),
                ],
                if (onSignOut != null && !targetOnly) ...[
                  const SizedBox(height: 32),
                  JmButton(
                    label: 'Keluar',
                    icon: Icons.logout,
                    backgroundColor: JajanColors.danger,
                    onPressed: () async {
                      try {
                        await onSignOut!();
                      } catch (_) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Belum berhasil keluar. Coba lagi.',
                              ),
                            ),
                          );
                        }
                      }
                    },
                  ),
                ],
              ],
            ),
    );
  }
}

class _BudgetEditor extends StatefulWidget {
  const _BudgetEditor({required this.initial});
  final int initial;
  @override
  State<_BudgetEditor> createState() => _BudgetEditorState();
}

class _BudgetEditorState extends State<_BudgetEditor> {
  late final _controller = TextEditingController(
    text: widget.initial.toString(),
  );
  String? _message;
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<JajanProvider>();
    final bolehUbah = p.bolehUbahJatahHarian;
    final tglBerikutnya = p.tanggalBisaUbahJatahBerikutnya;
    return JajanSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Jatah harian', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          const Text(
            'Jatah berlaku untuk perhitungan hari ini. Nilai 0 berarti belum diatur. Jatah hanya dapat diubah sebulan sekali.',
          ),
          if (!bolehUbah && tglBerikutnya != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: JajanColors.paleBlue,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: JajanColors.blue.withValues(alpha: 0.25),
                ),
              ),
              child: Text(
                'Jatah bulan ini sudah diatur. Kamu bisa mengubahnya lagi pada ${formatTanggal(tglBerikutnya)}.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: JajanColors.lightText,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          TextField(
            key: const ValueKey('budget_input'),
            controller: _controller,
            enabled: !p.isSaving && bolehUbah,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(12),
            ],
            decoration: const InputDecoration(
              labelText: 'Jatah per hari',
              prefixText: 'Rp ',
            ),
          ),
          const SizedBox(height: 16),
          JmButton(
            key: const ValueKey('save_budget'),
            label: bolehUbah ? 'Simpan jatah' : 'Terkunci sampai bulan depan',
            isLoading: p.isSaving,
            onPressed: bolehUbah
                ? () async {
                    final value = int.tryParse(_controller.text);
                    if (value == null) {
                      setState(() => _message = 'Isi jatah dalam rupiah.');
                      return;
                    }
                    final ok = await p.setJatahHarian(value);
                    if (mounted) {
                      setState(
                        () => _message = ok
                            ? 'Jatah berhasil disimpan.'
                            : p.actionError,
                      );
                    }
                  }
                : null,
          ),
          if (_message != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(_message!),
            ),
        ],
      ),
    );
  }
}

class _TargetHematSection extends StatelessWidget {
  const _TargetHematSection();

  Future<void> _bukaFormTarget(
    BuildContext context, [
    TargetHemat? original,
  ]) async {
    final namaController = TextEditingController(
      text: original?.namaTarget ?? '',
    );
    final targetController = TextEditingController(
      text: original != null ? original.targetNominal.toString() : '',
    );
    final terkumpulController = TextEditingController(
      text: original != null ? original.nominalTerkumpul.toString() : '0',
    );
    var tenggat =
        original?.tenggat ?? DateTime.now().add(const Duration(days: 30));

    try {
      final simpan = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
          builder: (ctx, setDialogState) => AlertDialog(
            title: Text(
              original == null ? 'Tambah Target Hemat' : 'Edit Target Hemat',
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    key: const ValueKey('target_name_input'),
                    controller: namaController,
                    maxLength: 50,
                    autofocus: true,
                    decoration: const InputDecoration(
                      labelText: 'Nama target',
                      hintText: 'Contoh: Beli Sepatu Baru',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const ValueKey('target_amount_input'),
                    controller: targetController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(12),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Target nominal',
                      prefixText: 'Rp ',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const ValueKey('target_saved_input'),
                    controller: terkumpulController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(12),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Nominal terkumpul',
                      prefixText: 'Rp ',
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: tenggat,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        setDialogState(() => tenggat = picked);
                      }
                    },
                    icon: const Icon(Icons.calendar_today_outlined, size: 18),
                    label: Text('Tenggat: ${formatTanggal(tenggat)}'),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Batal'),
              ),
              FilledButton(
                key: const ValueKey('confirm_save_target'),
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('Simpan'),
              ),
            ],
          ),
        ),
      );

      if (simpan != true || !context.mounted) return;

      final p = context.read<JajanProvider>();
      final targetNominal = int.tryParse(targetController.text.trim()) ?? 0;
      final terkumpul = int.tryParse(terkumpulController.text.trim()) ?? 0;

      final id = await p.simpanTargetHemat(
        original: original,
        namaTarget: namaController.text,
        targetNominal: targetNominal,
        nominalTerkumpul: terkumpul,
        tenggat: tenggat,
      );

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            id != null
                ? (original == null
                      ? 'Target hemat ditambahkan.'
                      : 'Target hemat diperbarui.')
                : p.actionError ?? 'Target hemat gagal disimpan.',
          ),
        ),
      );
    } finally {
      namaController.dispose();
      targetController.dispose();
      terkumpulController.dispose();
    }
  }

  Future<void> _bukaDialogNabung(
    BuildContext context,
    TargetHemat target,
  ) async {
    final controller = TextEditingController();
    try {
      final ok = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text('Nabung: ${target.namaTarget}'),
          content: TextField(
            controller: controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(12),
            ],
            decoration: const InputDecoration(
              labelText: 'Tambah nominal tabungan',
              prefixText: 'Rp ',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Simpan'),
            ),
          ],
        ),
      );

      if (ok != true || !context.mounted) return;
      final nominal = int.tryParse(controller.text.trim()) ?? 0;
      final p = context.read<JajanProvider>();
      final berhasil = await p.tambahTabunganTarget(target.id, nominal);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            berhasil
                ? 'Tabungan berhasil ditambahkan!'
                : p.actionError ?? 'Gagal menambah tabungan.',
          ),
        ),
      );
    } finally {
      controller.dispose();
    }
  }

  Future<void> _hapusTarget(BuildContext context, TargetHemat target) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus target hemat?'),
        content: Text('Target "${target.namaTarget}" akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Hapus',
              style: TextStyle(color: JajanColors.danger),
            ),
          ),
        ],
      ),
    );
    if (yakin != true || !context.mounted) return;
    final p = context.read<JajanProvider>();
    final ok = await p.hapusTargetHemat(target.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Target hemat dihapus.'
              : p.actionError ?? 'Gagal menghapus target.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<JajanProvider>();
    final targets = p.daftarTargetHemat;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Target Tabungan',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            FilledButton.icon(
              key: const ValueKey('add_target_hemat'),
              onPressed: p.isSaving ? null : () => _bukaFormTarget(context),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Tambah'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const _KartuTabungSisa(),
        const SizedBox(height: 12),
        if (targets.isEmpty)
          EmptyJajan(
            title: 'Belum ada target tabungan',
            message: 'Buat target barang atau tujuan hematmu dan pantau progresnya di sini.',
            action: () => _bukaFormTarget(context),
            actionLabel: 'Buat target',
          )
        else
          for (final target in targets) ...[
            JajanSurface(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          target.namaTarget,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: target.tercapai
                              ? JajanColors.green.withValues(alpha: 0.16)
                              : context.softBlue,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          target.tercapai ? 'Tercapai' : 'Berjalan',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: target.tercapai
                                ? JajanColors.green
                                : JajanColors.blue,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${formatRupiah(target.nominalTerkumpul)} / ${formatRupiah(target.targetNominal)}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: target.progres,
                      minHeight: 10,
                      color: target.tercapai
                          ? JajanColors.green
                          : JajanColors.blue,
                      backgroundColor: context.lineColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tenggat: ${formatTanggal(target.tenggat)} · ${(target.progres * 100).round()}%',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      if (!target.tercapai)
                        OutlinedButton.icon(
                          onPressed: p.isSaving
                              ? null
                              : () => _bukaDialogNabung(context, target),
                          icon: const Icon(Icons.savings_outlined, size: 18),
                          label: const Text('Nabung'),
                        ),
                      const Spacer(),
                      IconButton(
                        tooltip: 'Edit target',
                        onPressed: p.isSaving
                            ? null
                            : () => _bukaFormTarget(context, target),
                        icon: const Icon(Icons.edit_outlined),
                      ),
                      IconButton(
                        tooltip: 'Hapus target',
                        onPressed: p.isSaving
                            ? null
                            : () => _hapusTarget(context, target),
                        icon: const Icon(
                          Icons.delete_outline,
                          color: JajanColors.danger,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}

/// Menabung sisa jatah harian ke satu target. Sisa jatah dihitung ulang tiap
/// pukul 00.00, jadi kartu ini kembali aktif setiap hari.
class _KartuTabungSisa extends StatefulWidget {
  const _KartuTabungSisa();

  @override
  State<_KartuTabungSisa> createState() => _KartuTabungSisaState();
}

class _KartuTabungSisaState extends State<_KartuTabungSisa> {
  String? _targetId;

  Future<void> _tabung(JajanProvider p, TargetHemat target, int nominal) async {
    final ok = await p.tabungSisaJatah(target.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? '${formatRupiah(nominal)} ditabung ke "${target.namaTarget}".'
              : p.actionError ?? 'Sisa jatah gagal ditabung.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<JajanProvider>();
    final aktif = p.daftarTargetHemat.where((t) => !t.tercapai).toList();
    final sudah = p.targetSisaHariIni;
    final sisa = p.sisaJatahBisaDitabung;
    final terpilih =
        aktif.where((t) => t.id == _targetId).firstOrNull ?? aktif.firstOrNull;

    String? kendala;
    if (sudah == null) {
      if (!p.hasBudget) {
        kendala = 'Atur jatah harian dulu agar sisa jatah bisa dihitung.';
      } else if (aktif.isEmpty) {
        kendala = 'Buat target tabungan dulu untuk menampung sisa jatah.';
      } else if (sisa <= 0) {
        kendala = 'Belum ada sisa jatah hari ini untuk ditabung.';
      }
    }

    return JajanSurface(
      key: const ValueKey('kartu_tabung_sisa'),
      color: context.softBlue,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.savings_outlined, color: JajanColors.blue),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Tabung sisa jatah hari ini',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            formatRupiah(sudah != null ? sudah.sisaDitabung : sisa),
            key: const ValueKey('tabung_sisa_nominal'),
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 4),
          Text(
            sudah != null
                ? 'Sudah ditabung ke "${sudah.namaTarget}". '
                      'Bisa ditabung lagi besok setelah pukul 00.00.'
                : 'Direset otomatis tiap pukul 00.00. Sisa yang tidak '
                      'ditabung sebelum itu tidak terbawa ke besok.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (sudah == null && aktif.length > 1) ...[
            const SizedBox(height: 12),
            Text('Tabung ke', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final t in aktif)
                  ChoiceChip(
                    label: Text(t.namaTarget),
                    selected: terpilih?.id == t.id,
                    selectedColor: JajanColors.blue,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _targetId = t.id),
                  ),
              ],
            ),
          ],
          if (kendala != null) ...[
            const SizedBox(height: 12),
            Text(kendala, style: Theme.of(context).textTheme.bodySmall),
          ] else if (sudah == null && terpilih != null) ...[
            const SizedBox(height: 16),
            FilledButton.icon(
              key: const ValueKey('tabung_sisa_button'),
              onPressed: p.isSaving ? null : () => _tabung(p, terpilih, sisa),
              icon: const Icon(Icons.savings_outlined, size: 18),
              label: Text('Tabung ${formatRupiah(sisa)}'),
            ),
          ],
        ],
      ),
    );
  }
}
