import 'package:flutter/material.dart';
import 'package:biodata/bloc/biodata_bloc.dart';
import 'package:biodata/model/biodata.dart';
import 'package:biodata/ui/biodata_page.dart';
import 'package:biodata/widget/warning_dialog.dart';

class BiodataForm extends StatefulWidget {
  Biodata? biodata;

  BiodataForm({Key? key, this.biodata}) : super(key: key);

  @override
  _BiodataFormState createState() => _BiodataFormState();
}

class _BiodataFormState extends State<BiodataForm> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  String judul = "TAMBAH BIODATA";
  String tombolSubmit = "SIMPAN";

  final _namalengkapTextboxController = TextEditingController();
  final _tempatlahirTextboxController = TextEditingController();
  final _tanggallahirTextboxController = TextEditingController();
  final _jeniskelaminTextboxController = TextEditingController();
  final _alamatTextboxController = TextEditingController();
  final _nohpTextboxController = TextEditingController();
  final _pekerjaanTextboxController = TextEditingController();

  @override
  void initState() {
    super.initState();
    isUpdate();
  }

  isUpdate() {
    if (widget.biodata != null) {
      setState(() {
        judul = "UBAH BIODATA";
        tombolSubmit = "UBAH";
        _namalengkapTextboxController.text = widget.biodata!.nama_lengkap ?? '';
        _tempatlahirTextboxController.text = widget.biodata!.tempat_lahir ?? '';
        _tanggallahirTextboxController.text = widget.biodata!.tanggal_lahir ?? '';
        _jeniskelaminTextboxController.text = widget.biodata!.jenis_kelamin ?? '';
        _alamatTextboxController.text = widget.biodata!.alamat ?? '';
        _nohpTextboxController.text = widget.biodata!.no_hp ?? '';
        _pekerjaanTextboxController.text = widget.biodata!.pekerjaan ?? '';
      });
    } else {
      judul = "TAMBAH BIODATA";
      tombolSubmit = "SIMPAN";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(judul)),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                _namalengkapTextField(),
                _tempatlahirTextField(),
                _tanggallahirTextField(),
                _jeniskelaminTextField(),
                _alamatTextField(),
                _nohpTextField(),
                _pekerjaanTextField(),
                _buttonSubmit()
              ],
            ),
          ),
        ),
      ),
    );
  }

  //Membuat Textbox Nama Lengkap
  Widget _namalengkapTextField() {
    return TextFormField(
      decoration: const InputDecoration(labelText: "Nama Lengkap"),
      keyboardType: TextInputType.text,
      controller: _namalengkapTextboxController,
      validator: (value) {
        if (value!.isEmpty) {
          return "Nama Lengkap harus diisi";
        }
        return null;
      },
    );
  }

  //Membuat Textbox Tempat Lahir
  Widget _tempatlahirTextField() {
    return TextFormField(
      decoration: const InputDecoration(labelText: "Tempat Lahir"),
      keyboardType: TextInputType.text,
      controller: _tempatlahirTextboxController,
      validator: (value) {
        if (value!.isEmpty) {
          return "Tempat Lahir harus diisi";
        }
        return null;
      },
    );
  }

  //Membuat Textbox Tanggal Lahir
  Widget _tanggallahirTextField() {
    return TextFormField(
      decoration: const InputDecoration(labelText: "Tanggal Lahir"),
      keyboardType: TextInputType.number,
      controller: _tanggallahirTextboxController,
      validator: (value) {
        if (value!.isEmpty) {
          return "Tanggal Lahir harus diisi";
        }
        return null;
      },
    );
  }

  //Membuat Textbox Jenis Kelamin
  Widget _jeniskelaminTextField() {
    return TextFormField(
      decoration: const InputDecoration(labelText: "Jenis Kelamin"),
      keyboardType: TextInputType.number,
      controller: _jeniskelaminTextboxController,
      validator: (value) {
        if (value!.isEmpty) {
          return "Jenis Kelamin harus diisi";
        }
        return null;
      },
    );
  }

  //Membuat Textbox Alamat
  Widget _alamatTextField() {
    return TextFormField(
      decoration: const InputDecoration(labelText: "Alamat"),
      keyboardType: TextInputType.text,
      controller: _alamatTextboxController,
      validator: (value) {
        if (value!.isEmpty) {
          return "Alamat harus diisi";
        }
        return null;
      },
    );
  }

  //Membuat Textbox No Hp
  Widget _nohpTextField() {
    return TextFormField(
      decoration: const InputDecoration(labelText: "No Hp"),
      keyboardType: TextInputType.number,
      controller: _nohpTextboxController,
      validator: (value) {
        if (value!.isEmpty) {
          return "No Hp harus diisi";
        }
        return null;
      },
    );
  }

  //Membuat Textbox Pekerjaan
  Widget _pekerjaanTextField() {
    return TextFormField(
      decoration: const InputDecoration(labelText: "Pekerjaan"),
      keyboardType: TextInputType.text,
      controller: _pekerjaanTextboxController,
      validator: (value) {
        if (value!.isEmpty) {
          return "Pekerjaan harus diisi";
        }
        return null;
      },
    );
  }

  //Membuat Tombol Simpan/Ubah
  Widget _buttonSubmit() {
    return OutlinedButton(
        child: Text(tombolSubmit),
        onPressed: () {
          var validate = _formKey.currentState!.validate();
          if (validate) {
            if (!_isLoading) {
              if (widget.biodata != null) {
                //kondisi update biodata
                ubah();
              } else {
                //kondisi tambah biodata
                simpan();
              }
            }
          }
        });
  }

  simpan() {
    setState(() {
      _isLoading = true;
    });
    Biodata createBiodata = Biodata(id: null);
    createBiodata.nama_lengkap = _namalengkapTextboxController.text;
    createBiodata.tempat_lahir = _tempatlahirTextboxController.text;
    createBiodata.tanggal_lahir = _tanggallahirTextboxController.text;
    createBiodata.jenis_kelamin = _jeniskelaminTextboxController.text;
    createBiodata.alamat = _alamatTextboxController.text;
    createBiodata.no_hp = _nohpTextboxController.text;
    createBiodata.pekerjaan = _pekerjaanTextboxController.text;
    BiodataBloc.addBiodata(biodata: createBiodata).then((value) {
      Navigator.of(context).push(MaterialPageRoute(
          builder: (BuildContext context) => const BiodataPage()));
    }, onError: (error) {
      showDialog(
        context: context,
        builder: (BuildContext context) => const WarningDialog(
          description: "Simpan gagal, silahkan coba lagi",
        ),
      );
    });
    setState(() {
      _isLoading = false;
    });
  }

  ubah() {
    setState(() {
      _isLoading = true;
    });
    
    // Validasi data sebelum update
    if (widget.biodata?.id == null) {
      setState(() {
        _isLoading = false;
      });
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("ERROR"),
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
    
    Biodata updateBiodata = Biodata(id: widget.biodata?.id);
    updateBiodata.nama_lengkap = _namalengkapTextboxController.text;
    updateBiodata.tempat_lahir = _tempatlahirTextboxController.text;
    updateBiodata.tanggal_lahir = _tanggallahirTextboxController.text;
    updateBiodata.jenis_kelamin = _jeniskelaminTextboxController.text;
    updateBiodata.alamat = _alamatTextboxController.text;
    updateBiodata.no_hp = _nohpTextboxController.text;
    updateBiodata.pekerjaan = _pekerjaanTextboxController.text;
    BiodataBloc.updateBiodata(biodata: updateBiodata).then((value) {
      print("Update berhasil: $value");
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
      Navigator.of(context).push(MaterialPageRoute(
          builder: (BuildContext context) => const BiodataPage()));
    }, onError: (error) {
      print("Error update: $error");
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
      showDialog(
          context: context,
          builder: (BuildContext context) => AlertDialog(
                title: const Text("GAGAL"),
                content: Text("Error: $error"),
                actions: [
                  OutlinedButton(
                    child: const Text("OK"),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ));
    }).catchError((error) {
      print("Catch error: $error");
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
      showDialog(
          context: context,
          builder: (BuildContext context) => AlertDialog(
                title: const Text("ERROR"),
                content: Text("Terjadi kesalahan: $error"),
                actions: [
                  OutlinedButton(
                    child: const Text("OK"),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ));
    });
  }
}
