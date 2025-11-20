class Biodata {
  int? id;
  String? nama_lengkap;
  String? tempat_lahir;
  String? tanggal_lahir;
  String? jenis_kelamin;
  String? alamat;
  String? no_hp;
  String? pekerjaan;

  Biodata(
      {this.id,
      this.nama_lengkap,
      this.tempat_lahir,
      this.tanggal_lahir,
      this.jenis_kelamin,
      this.alamat,
      this.no_hp,
      this.pekerjaan});

  factory Biodata.fromJson(Map<String, dynamic> obj) {
    return Biodata(
        id: obj['id'] is int ? obj['id'] : int.tryParse(obj['id'].toString()),
        nama_lengkap: obj['nama_lengkap'],
        tempat_lahir: obj['tempat_lahir'],
        tanggal_lahir: obj['tanggal_lahir'],
        jenis_kelamin: obj['jenis_kelamin'],
        alamat: obj['alamat'],
        no_hp: obj['no_hp'],
        pekerjaan: obj['pekerjaan']);
  }
}
