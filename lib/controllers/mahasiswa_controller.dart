import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/mahasiswa.dart';

class MahasiswaController extends GetxController {
  var mahasiswaList = <Mahasiswa>[].obs;

  // Emulator Android Studio:
  final String apiUrl = 'http://10.0.2.2:8000/api/mahasiswa';
  // flutter run di Chrome/Windows:
  // final String apiUrl = 'http://127.0.0.1:8000/api/mahasiswa';
  // HP asli: ganti dengan IP laptop, contoh http://192.168.1.10:8000/api/mahasiswa

  @override
  void onInit() {
    super.onInit();
    tangkapDataMahasiswa();
  }

  Future<void> tangkapDataMahasiswa() async {
    try {
      final response = await http.get(Uri.parse(apiUrl));
      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        mahasiswaList.value =
            data.map((item) => Mahasiswa.fromJson(item)).toList();
      } else {
        Get.snackbar('Error', 'Gagal ambil data mahasiswa');
      }
    } catch (e) {
      Get.snackbar('Error', 'Tidak bisa terhubung ke server');
    }
  }

  Future<void> simpanMahasiswa(Mahasiswa mahasiswa) async {
    final response = await http.post(
      Uri.parse(apiUrl),
      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
      body: json.encode(mahasiswa.toJson()),
    );
    if (response.statusCode == 201) {
      mahasiswaList.add(Mahasiswa.fromJson(json.decode(response.body)));
    } else {
      Get.snackbar('Gagal', 'Gagal simpan data: ${response.body}');
    }
  }

  Future<void> ubahMahasiswa(int id, Mahasiswa mahasiswa) async {
    final response = await http.put(
      Uri.parse('$apiUrl/$id'),
      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
      body: json.encode(mahasiswa.toJson()),
    );
    if (response.statusCode == 200) {
      final index = mahasiswaList.indexWhere((m) => m.id == id);
      if (index != -1) {
        mahasiswaList[index] = Mahasiswa.fromJson(json.decode(response.body));
      }
    } else {
      Get.snackbar('Gagal', 'Gagal ubah data: ${response.body}');
    }
  }

  Future<void> hapusMahasiswa(int id) async {
    final response = await http.delete(
      Uri.parse('$apiUrl/$id'),
      headers: {"Accept": "application/json"},
    );
    if (response.statusCode == 204) {
      mahasiswaList.removeWhere((m) => m.id == id);
    } else {
      Get.snackbar('Gagal', 'Gagal hapus data');
    }
  }
}