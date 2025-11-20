import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:biodata/helpers/api.dart'; 
import 'package:biodata/helpers/api_url.dart';
import 'package:biodata/model/biodata.dart';

class BiodataBloc {
  // Helper function untuk parsing response yang konsisten
  static bool _parseResponse(http.Response response) {
    print("Response status: ${response.statusCode}");
    print("Response body: ${response.body}");
    
    if (response.statusCode == 200 || response.statusCode == 201) {
      if (response.body.isNotEmpty) {
        try {
          var jsonObj = json.decode(response.body);
          if (jsonObj is Map<String, dynamic>) {
            // Cek berbagai kemungkinan field response dari backend
            var result = jsonObj['data'] ?? jsonObj['status'] ?? jsonObj['success'];
            if (result != null) {
              if (result is bool) {
                return result;
              } else if (result is String) {
                return result.toLowerCase() == 'true' || result.toLowerCase() == 'success';
              } else if (result is int) {
                return result == 1 || result == 200;
              }
            }
            return true; // Default success jika tidak ada field yang jelas
          }
        } catch (e) {
          print("Error parsing JSON: $e");
          return true; // Jika parsing gagal, anggap berhasil
        }
      }
      return true; // Jika response kosong, anggap berhasil
    } else {
      throw Exception("Server error: ${response.statusCode}");
    }
  }
  static Future<List<Biodata>> getBiodatas() async {
    String apiUrl = ApiUrl.listBiodata;
    var response = await Api().get(apiUrl);
    
    try {
      List<dynamic> listBiodata = json.decode(response.body) as List;
      List<Biodata> biodatas = [];
      for (int i = 0; i < listBiodata.length; i++) {
        biodatas.add(Biodata.fromJson(listBiodata[i]));
      }
      return biodatas;
    } catch (e) {
      print("Error parsing biodata list: $e");
      print("Response body: ${response.body}");
      rethrow;
    }
  }

  static Future<bool> addBiodata({Biodata? biodata}) async {
    String apiUrl = ApiUrl.createBiodata;

    var body = {
      "nama_lengkap": biodata!.nama_lengkap,
      "tempat_lahir": biodata.tempat_lahir,
      "tanggal_lahir": biodata.tanggal_lahir.toString(),
      "jenis_kelamin": biodata.jenis_kelamin,
      "alamat": biodata.alamat,
      "no_hp": biodata.no_hp.toString(),
      "pekerjaan": biodata.pekerjaan
    };

    try {
      var response = await Api().post(apiUrl, body);
      return _parseResponse(response);
    } catch (e) {
      print("Error in addBiodata: $e");
      rethrow;
      
    }
  }

  static Future<bool> updateBiodata({required Biodata biodata}) async {
    String apiUrl = ApiUrl.updateBiodata(biodata.id!);
    print("Update URL: $apiUrl");

    var body = {
      "nama_lengkap": biodata!.nama_lengkap,
      "tempat_lahir": biodata.tempat_lahir,
      "tanggal_lahir": biodata.tanggal_lahir.toString(),
      "jenis_kelamin": biodata.jenis_kelamin,
      "alamat": biodata.alamat,
      "no_hp": biodata.no_hp.toString(),
      "pekerjaan": biodata.pekerjaan
    };
    print("Body : $body");
    
    try {
      // Method override agar backend CI4 yang membaca POST tetap bisa memproses sebagai PUT
      body['_method'] = 'PUT';
      var response = await Api().post(apiUrl, body);
      return _parseResponse(response);
    } catch (e) {
      print("Error in updateBiodata: $e");
      rethrow;
    }
  }

  static Future<bool> deleteBiodata({int? id}) async {
    String apiUrl = ApiUrl.deleteBiodata(id!);
    print("Delete URL: $apiUrl");

    try {
      var response = await Api().delete(apiUrl);
      return _parseResponse(response);
    } catch (e) {
      print("Error in deleteBiodata: $e");
      rethrow;
    }
  }
}
