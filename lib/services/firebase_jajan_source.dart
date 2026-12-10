import '../data/jajan_source.dart';
import '../models/jajan.dart';
import '../models/kategori.dart';
import '../models/target_hemat.dart';
import '../models/user_lencana.dart';
import 'jajan_repository.dart';
import 'kategori_repository.dart';
import 'lencana_repository.dart';
import 'target_hemat_repository.dart';
import 'user_repository.dart';

/// Satu instance per sesi akun. UID dipatok agar operasi tertunda tidak
/// berpindah ke akun baru ketika pengguna keluar/ganti akun.
class FirebaseJajanSource implements JajanSource {
  FirebaseJajanSource(String uid)
    : _jajan = JajanRepository(uid: uid),
      _kategori = KategoriRepository(uid: uid),
      _user = UserRepository(uid: uid),
      _lencana = LencanaRepository(uid: uid),
      _target = TargetHematRepository(uid: uid);
  final JajanRepository _jajan;
  final KategoriRepository _kategori;
  final UserRepository _user;
  final LencanaRepository _lencana;
  final TargetHematRepository _target;

  @override
  Stream<List<Jajan>> streamJajan() => _jajan.streamJajan();
  @override
  Stream<List<Kategori>> streamKategori() => _kategori.streamKategori();
  @override
  Stream<Map<String, dynamic>?> streamPengguna() => _user.streamPenggunaMap();
  @override
  Stream<List<UserLencana>> streamUserLencana() =>
      _lencana.streamUserLencana();
  @override
  Stream<List<TargetHemat>> streamTargetHemat() => _target.streamTargetHemat();
  @override
  Future<String> tambahJajan(Jajan value) => _jajan.tambahJajan(value);
  @override
  Future<void> ubahJajan(Jajan value) => _jajan.ubahJajan(value);
  @override
  Future<void> hapusJajan(String id) => _jajan.hapusJajan(id);
  @override
  Future<String> tambahKategori(String nama) => _kategori.tambahKategori(nama);
  @override
  Future<void> setJatahHarian(int nilai) => _user.setJatahHarian(nilai);
  @override
  Future<void> setNamaPanggilan(String nama) => _user.setNamaPanggilan(nama);
  @override
  Future<void> setTema(String tema) => _user.setTema(tema);
  @override
  Future<void> setAvatar(String avatarId) => _user.setAvatar(avatarId);
  @override
  Future<void> setTabunganOtomatisTerakhir(String kunciHari) =>
      _user.setTabunganOtomatisTerakhir(kunciHari);
  @override
  Future<void> simpanStreak({
    required int streakSekarang,
    required int streakTerbaik,
  }) => _user.simpanStreak(
    streakSekarang: streakSekarang,
    streakTerbaik: streakTerbaik,
  );
  @override
  Future<void> catatHariAktif(String tanggalKey) =>
      _user.catatHariAktif(tanggalKey);
  @override
  Future<void> bukaLencana(String lencanaId) => _lencana.bukaLencana(lencanaId);
  @override
  Future<String> tambahTargetHemat(TargetHemat value) =>
      _target.tambahTargetHemat(value);
  @override
  Future<void> ubahTargetHemat(TargetHemat value) =>
      _target.ubahTargetHemat(value);
  @override
  Future<void> hapusTargetHemat(String id) => _target.hapusTargetHemat(id);
}
