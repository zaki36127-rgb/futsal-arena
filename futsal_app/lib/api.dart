import 'package:dio/dio.dart';

typedef Json = Map<String, dynamic>;

// 10.0.2.2 = localhost PC dari emulator Android.
// Ganti lewat: flutter run --dart-define=API=http://IP:8000/api
const baseUrl =
    String.fromEnvironment('API', defaultValue: 'http://10.0.2.2:8000/api');

final dio = Dio(BaseOptions(
  baseUrl: '$baseUrl/',
  connectTimeout: const Duration(seconds: 5),
  receiveTimeout: const Duration(seconds: 5),
  headers: {'Accept': 'application/json'},
));

// Ubah error Dio jadi pesan ramah (termasuk pesan validasi dari Laravel)
String errMsg(Object e) {
  if (e is DioException) {
    final d = e.response?.data;
    if (d is Map && d['message'] != null) return d['message'].toString();
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout) {
      return 'Tidak bisa terhubung ke server';
    }
  }
  return 'Terjadi kesalahan';
}

class Api {
  final String res;
  Api(this.res);

  Future<List<Json>> list() async {
    final r = await dio.get(res);
    return List<Json>.from(r.data);
  }

  Future<void> save(Json data, {dynamic id}) async {
    if (id == null) {
      await dio.post(res, data: data);
    } else {
      await dio.put('$res/$id', data: data);
    }
  }

  Future<void> remove(dynamic id) async => dio.delete('$res/$id');
}
