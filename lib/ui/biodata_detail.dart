import 'package:flutter/material.dart';
import 'package:biodata/model/biodata.dart';
import 'package:biodata/ui/biodata_form.dart';
import 'package:biodata/bloc/biodata_bloc.dart';
import 'package:biodata/ui/biodata_page.dart';

class BiodataDetail extends StatefulWidget {
  Biodata? biodata;

  BiodataDetail({Key? key, this.biodata}) : super(key: key);

  @override
  _BiodataDetailState createState() => _BiodataDetailState();
}

class _BiodataDetailState extends State<BiodataDetail> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Biodata'),
      ),
      body: Center(
        child: Column(
          children: [
            Text(
              "Nama Lengkap : ${widget.biodata?.nama_lengkap ?? 'Tidak ada'}",
              style: const TextStyle(fontSize: 20.0),
            ),
            Text(
              "Tempat Lahir : ${widget.biodata?.tempat_lahir ?? 'Tidak ada'}",
              style: const TextStyle(fontSize: 18.0),
            ),
            Text(
              "Tanggal Lahir : ${widget.biodata?.tanggal_lahir ?? 'Tidak ada'}",
              style: const TextStyle(fontSize: 18.0),
            ),
            Text(
              "Jenis Kelamin : ${widget.biodata?.jenis_kelamin ?? 'Tidak ada'}",
              style: const TextStyle(fontSize: 18.0),
            ),
            Text(
              "Alamat : ${widget.biodata?.alamat ?? 'Tidak ada'}",
              style: const TextStyle(fontSize: 18.0),
            ),
            Text(
              "No Hp : ${widget.biodata?.no_hp ?? 'Tidak ada'}",
              style: const TextStyle(fontSize: 18.0),
            ),
            Text(
              "Pekerjaan : ${widget.biodata?.pekerjaan ?? 'Tidak ada'}",
              style: const TextStyle(fontSize: 18.0),
            ),
            _tombolHapusEdit()
          ],
        ),
      ),
    );
  }

  Widget _tombolHapusEdit() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        //Tombol Edit
        OutlinedButton(
            child: const Text("EDIT"),
            onPressed: () {
              if (widget.biodata != null) {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => BiodataForm(
                              biodata: widget.biodata,
                            )));
              }
            }),
        //Tombol Hapus
        OutlinedButton(
            child: const Text("DELETE"), onPressed: () => confirmHapus()),
      ],
    );
  }

  void confirmHapus() {
    AlertDialog alertDialog = AlertDialog(
      content: const Text("Yakin ingin menghapus data ini?"),
      actions: [
        //tombol hapus
        OutlinedButton(
          child: const Text("Ya"),
          onPressed: () {
            Navigator.pop(context); // Tutup dialog
            hapusData();
          },
        ),
        //tombol batal
        OutlinedButton(
          child: const Text("Batal"),
          onPressed: () => Navigator.pop(context),
        )
      ],
    );

    showDialog(builder: (context) => alertDialog, context: context);
  }

  void hapusData() async {
    if (widget.biodata?.id == null) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          content: const Text("ID biodata tidak valid"),
          actions: [
            OutlinedButton(
              child: const Text("OK"),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      );
      return;
    }
    
    try {
      await BiodataBloc.deleteBiodata(id: widget.biodata!.id).then((value) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const BiodataPage()),
        );
      }, onError: (error) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            content: Text("Hapus gagal: $error"),
            actions: [
              OutlinedButton(
                child: const Text("OK"),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        );
      });
    } catch (e) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          content: Text("Error: $e"),
          actions: [
            OutlinedButton(
              child: const Text("OK"),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      );
    }
  }
}
