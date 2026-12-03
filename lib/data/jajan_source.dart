import '../models/jajan.dart';
import '../models/kategori.dart';
import '../models/user_lencana.dart';

/// Batas antara state UI dan repository. Implementasi produksi tetap memakai
/// repository Zara; implementasi memori hanya untuk demo dan pengujian.
abstract interface class JajanSource {
  Stream<List<Jajan>> streamJajan();
  Stream<List<Kategori>> streamKategori();
  Stream<Map<String, dynamic>?> streamPengguna();
  Stream<List<UserLencana>> streamUserLencana();
  Future<String> tambahJajan(Jajan value);
  Future<void> ubahJajan(Jajan value);
  Future<void> hapusJajan(String id);
  Future<String> tambahKategori(String nama);
  Future<void> setJatahHarian(int nilai);
  Future<void> setNamaPanggilan(String nama);
  Future<void> setTema(String tema);
  Future<void> simpanStreak({
    required int streakSekarang,
    required int streakTerbaik,
  });
  Future<void> catatHariAktif(String tanggalKey);
  Future<void> bukaLencana(String lencanaId);
}