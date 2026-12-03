import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/jajan.dart';
import '../providers/jajan_provider.dart';
import '../vaka_ui/navigation/jajan_adaptive_shell.dart';
import '../vaka_ui/navigation/jajan_destinations.dart';
import '../screens/jajan_detail_page.dart';
import '../screens/jajan_form_page.dart';
import '../screens/jajan_history_page.dart';
import '../screens/jajan_home_page.dart';
import '../screens/jajan_preferences_page.dart';
import '../screens/jajan_shared.dart';
import '../screens/jajan_statistics_page.dart';
import '../screens/jajan_streak_page.dart';
import '../screens/profile_page.dart';

class JajanWorkspace extends StatefulWidget {
  const JajanWorkspace({
    super.key,
    this.onSignOut,
    this.demo = false,
  });

  final Future<void> Function()? onSignOut;
  final bool demo;

  @override
  State<JajanWorkspace> createState() => _JajanWorkspaceState();
}

class _JajanWorkspaceState extends State<JajanWorkspace> {
  int _index = 0;

  void _select(int value) {
    if (context.read<JajanProvider>().isSaving) return;

    Navigator.of(context).popUntil((route) => route.isFirst);
    setState(() => _index = value);
  }

  Widget _shell(Widget body, {bool route = false}) {
    final p = context.watch<JajanProvider>();

    return JajanAdaptiveShell(
      selectedIndex: _index,
      onSelected: _select,
      nickname: p.namaPanggilan,
      showMobileNavigation:
          !route && (_index < 4 || _index == 6),
      child: Column(
        children: [
          if (widget.demo)
            Container(
              width: double.infinity,
              color: Theme.of(context).colorScheme.secondaryContainer,
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 6,
              ),
              child: const Text(
                'DEMO · DATA CONTOH DI MEMORI · RESET SAAT DITUTUP',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          const JajanDataNotice(),
          Expanded(child: body),
        ],
      ),
    );
  }

  Future<void> _form([Jajan? original]) async {
    final id = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => _RouteHost(
          onSelect: _select,
          demo: widget.demo,
          index: _index,
          child: JajanFormPage(original: original),
        ),
      ),
    );

    if (mounted && id != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            original == null
                ? 'Jajan berhasil disimpan.'
                : 'Jajan berhasil diperbarui.',
          ),
        ),
      );
    }
  }

  void _detail(Jajan j) => Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => _RouteHost(
        onSelect: _select,
        demo: widget.demo,
        index: _index,
        child: JajanDetailPage(id: j.id, onEdit: _form),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _index == 0,
    onPopInvokedWithResult: (didPop, result) {
      if (!didPop && _index != 0) _select(0);
    },
    child: _shell(
      switch (_index) {
        0 => JajanHomePage(
          onAdd: _form,
          onDetail: _detail,
          onHistory: () => _select(1),
          onTarget: () => _select(4),
          onSettings: () => _select(5),
          onProfile: () => _select(6),
        ),
        1 => JajanHistoryPage(onDetail: _detail),
        2 => JajanStatisticsPage(onHistory: () => _select(1)),
        3 => JajanStreakPage(onTarget: () => _select(4)),
        6 => ProfilePage(
          onTarget: () => _select(4),
          onSignOut: widget.onSignOut,
          onBack: () => _select(0),
        ),
        4 || 5 => JajanPreferencesPage(
          targetOnly: _index == 4,
          onSignOut: widget.onSignOut,
          onBack: () => _select(0),
        ),
        _ => JajanPage(
          title: jajanDestinations[_index].label,
          child: EmptyJajan(
            title: 'Statistik sedang disiapkan',
            message: 'Sementara itu, lihat pengeluaranmu di Riwayat.',
            action: () => _select(1),
            actionLabel: 'Lihat riwayat',
          ),
        ),
      },
    ),
  );
}

class _RouteHost extends StatelessWidget {
  const _RouteHost({
    required this.onSelect,
    required this.demo,
    required this.index,
    required this.child,
  });

  final ValueChanged<int> onSelect;
  final bool demo;
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.watch<JajanProvider>();

    return JajanAdaptiveShell(
      selectedIndex: index,
      onSelected: onSelect,
      nickname: p.namaPanggilan,
      showMobileNavigation: false,
      child: Column(
        children: [
          if (demo)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(6),
              color: Theme.of(context).colorScheme.secondaryContainer,
              child: const Text(
                'DEMO · DATA CONTOH DI MEMORI',
                style: TextStyle(fontSize: 10),
              ),
            ),
          const JajanDataNotice(),
          Expanded(child: child),
        ],
      ),
    );
  }
}
