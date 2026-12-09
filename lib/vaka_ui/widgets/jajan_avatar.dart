import 'package:flutter/material.dart';

import '../jajan_theme.dart';

/// Avatar bawaan untuk foto profil. Hanya [id] yang disimpan di akun, jadi
/// ikon dan warna bisa diganti tanpa mengubah data pengguna.
class AvatarPilihan {
  const AvatarPilihan({
    required this.id,
    required this.label,
    required this.ikon,
    required this.warna,
  });

  final String id;
  final String label;
  final IconData ikon;
  final Color warna;
}

const daftarAvatar = <AvatarPilihan>[
  AvatarPilihan(
    id: 'ramen',
    label: 'Ramen',
    ikon: Icons.ramen_dining,
    warna: Color(0xFFF97316),
  ),
  AvatarPilihan(
    id: 'kopi',
    label: 'Kopi',
    ikon: Icons.coffee,
    warna: Color(0xFF92400E),
  ),
  AvatarPilihan(
    id: 'es_krim',
    label: 'Es krim',
    ikon: Icons.icecream,
    warna: Color(0xFFEC4899),
  ),
  AvatarPilihan(
    id: 'kue',
    label: 'Kue',
    ikon: Icons.cookie,
    warna: JajanColors.yellow,
  ),
  AvatarPilihan(
    id: 'pizza',
    label: 'Pizza',
    ikon: Icons.local_pizza,
    warna: JajanColors.danger,
  ),
  AvatarPilihan(
    id: 'roti',
    label: 'Roti',
    ikon: Icons.bakery_dining,
    warna: Color(0xFFB45309),
  ),
  AvatarPilihan(
    id: 'celengan',
    label: 'Celengan',
    ikon: Icons.savings,
    warna: JajanColors.green,
  ),
  AvatarPilihan(
    id: 'kucing',
    label: 'Kucing',
    ikon: Icons.pets,
    warna: Color(0xFF8B5CF6),
  ),
  AvatarPilihan(
    id: 'roket',
    label: 'Roket',
    ikon: Icons.rocket_launch,
    warna: JajanColors.blue,
  ),
  AvatarPilihan(
    id: 'game',
    label: 'Game',
    ikon: Icons.sports_esports,
    warna: Color(0xFF14B8A6),
  ),
  AvatarPilihan(
    id: 'senyum',
    label: 'Senyum',
    ikon: Icons.sentiment_very_satisfied,
    warna: Color(0xFFF59E0B),
  ),
  AvatarPilihan(
    id: 'buku',
    label: 'Buku',
    ikon: Icons.menu_book,
    warna: Color(0xFF6366F1),
  ),
];

AvatarPilihan? cariAvatar(String? id) {
  if (id == null) return null;
  for (final a in daftarAvatar) {
    if (a.id == id) return a;
  }
  return null;
}

/// Lingkaran avatar. Bila [avatarId] kosong atau tidak dikenal, tampil ikon
/// orang bawaan seperti sebelumnya.
class JajanAvatar extends StatelessWidget {
  const JajanAvatar({super.key, this.avatarId, this.radius = 20});

  final String? avatarId;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final avatar = cariAvatar(avatarId);
    if (avatar == null) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: JajanColors.paleBlue,
        child: Icon(
          Icons.person_outline,
          size: radius * 1.1,
          color: JajanColors.blue,
        ),
      );
    }
    return Semantics(
      label: 'Avatar ${avatar.label}',
      child: CircleAvatar(
        radius: radius,
        backgroundColor: avatar.warna.withValues(alpha: 0.18),
        child: Icon(avatar.ikon, size: radius * 1.1, color: avatar.warna),
      ),
    );
  }
}

/// Lembar pilih avatar. Mengembalikan id avatar yang dipilih, atau null bila
/// ditutup tanpa memilih.
Future<String?> pilihAvatarSheet(
  BuildContext context, {
  String? terpilih,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pilih avatar',
              style: Theme.of(sheetContext).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                for (final a in daftarAvatar)
                  _PilihanAvatar(
                    avatar: a,
                    dipilih: a.id == terpilih,
                    onTap: () => Navigator.pop(sheetContext, a.id),
                  ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class _PilihanAvatar extends StatelessWidget {
  const _PilihanAvatar({
    required this.avatar,
    required this.dipilih,
    required this.onTap,
  });

  final AvatarPilihan avatar;
  final bool dipilih;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: dipilih,
    label: avatar.label,
    child: InkWell(
      key: ValueKey('avatar_${avatar.id}'),
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: SizedBox(
        width: 72,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: dipilih ? JajanColors.blue : Colors.transparent,
                  width: 3,
                ),
              ),
              child: JajanAvatar(avatarId: avatar.id, radius: 28),
            ),
            const SizedBox(height: 4),
            Text(
              avatar.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: dipilih ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
