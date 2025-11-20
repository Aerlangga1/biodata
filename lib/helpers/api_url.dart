class ApiUrl {
  static const String baseUrl = 'http://localhost/biodata_api/public';

  static const String registrasi = '$baseUrl/registrasi';
  static const String login = '$baseUrl/login';
  static const String listBiodata = '$baseUrl/biodata';
  static const String createBiodata = '$baseUrl/biodata';

  static String updateBiodata(int id) => '$baseUrl/biodata/$id';
  static String showBiodata(int id) => '$baseUrl/biodata/$id';
  static String deleteBiodata(int id) => '$baseUrl/biodata/$id';
}
