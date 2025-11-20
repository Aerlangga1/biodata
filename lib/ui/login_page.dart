import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:biodata/ui/biodata_page.dart';
import 'package:biodata/ui/registrasi_page.dart';
import '../bloc/login_bloc.dart';
import '../helpers/user_info.dart';
import '../helpers/app_exception.dart';
import '../widget/warning_dialog.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  final _emailTextboxController = TextEditingController();
  final _passwordTextboxController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.purple.shade100,
                  child: Icon(Icons.lock_outline,
                      size: 48, color: Colors.pink.shade200),
                ),
                const SizedBox(height: 24),
                Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 32),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _emailTextField(),
                          const SizedBox(height: 16),
                          _passwordTextField(),
                          const SizedBox(height: 24),
                          _buttonLogin(),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                _menuRegistrasi(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _emailTextField() {
    return TextFormField(
      decoration: const InputDecoration(labelText: "Email"),
      keyboardType: TextInputType.emailAddress,
      controller: _emailTextboxController,
      validator: (value) {
        if (value!.isEmpty) {
          return 'Email harus diisi';
        }
        return null;
      },
    );
  }

  Widget _passwordTextField() {
    return TextFormField(
      decoration: const InputDecoration(labelText: "Password"),
      keyboardType: TextInputType.text,
      obscureText: true,
      controller: _passwordTextboxController,
      validator: (value) {
        if (value!.isEmpty) {
          return "Password harus diisi";
        }
        return null;
      },
    );
  }

  Widget _buttonLogin() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(vertical: 12),
          elevation: 2,
          backgroundColor: Colors.blue.shade700,
        ),
        child: _isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
            : const Text(
                "Login",
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
        onPressed: () {
          var validate = _formKey.currentState!.validate();
          if (validate) {
            if (!_isLoading) _submit();
          }
        },
      ),
    );
  }

  void _submit() {
    _formKey.currentState!.save();
    setState(() {
      _isLoading = true;
    });

    LoginBloc.login(
      email: _emailTextboxController.text,
      password: _passwordTextboxController.text,
    ).then(
      (value) async {
        await UserInfo().setToken(value.token.toString());
        await UserInfo().setUserID(
          int.parse(value.userID.toString()),
        );

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const BiodataPage()),
        );
      },
      onError: (error) {
        print(error);
        String errorMessage = "Login gagal, silahkan coba lagi";

        if (error is BadRequestException) {
          errorMessage = _extractErrorMessage(error.toString());
        } else if (error is UnauthorisedException) {
          errorMessage = _extractErrorMessage(error.toString());
        } else if (error is InvalidInputException) {
          errorMessage = _extractErrorMessage(error.toString());
        } else if (error is FetchDataException) {
          errorMessage = error.toString();
        } else {
          errorMessage = error.toString();
        }

        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) => WarningDialog(
            description: errorMessage,
          ),
        );
      },
    ).whenComplete(() {
      setState(() {
        _isLoading = false;
      });
    });
  }

  Widget _menuRegistrasi() {
    return Center(
      child: InkWell(
        child: const Text("Registrasi", style: TextStyle(color: Colors.pink)),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const RegistrasiPage()),
          );
        },
      ),
    );
  }

  String _extractErrorMessage(String errorString) {
    try {
      String jsonString = errorString;

      final idx = errorString.indexOf(':');
      if (idx != -1) {
        jsonString = errorString.substring(idx + 1).trim();
      }

      var jsonObj = jsonDecode(jsonString);

      if (jsonObj is Map) {
        if (jsonObj.containsKey('messages')) {
          final messages = jsonObj['messages'];
          if (messages is Map && messages.containsKey('error')) {
            return messages['error'].toString();
          }
        }

        // fallback keys
        if (jsonObj.containsKey('message'))
          return jsonObj['message'].toString();
        if (jsonObj.containsKey('error')) return jsonObj['error'].toString();
      }
    } catch (e) {
      // ignore json parse errors and try regex fallbacks below
      // keep debug print for diagnostics
      print("Error parsing error message: $e");
    }

    // Last resort: extract the first matching "error" string via regex
    try {
      final reg = RegExp(r'"error"\s*:\s*"([^"]+)"');
      final m = reg.firstMatch(errorString);
      if (m != null && m.groupCount >= 1) return m.group(1)!.toString();

      // If there are quoted strings, return the last quoted fragment (likely the detailed message)
      final q = RegExp(r'"([^"]+)"');
      final all = q
          .allMatches(errorString)
          .map((m) => m.group(1))
          .whereType<String>()
          .toList();
      if (all.isNotEmpty) return all.last;
    } catch (e) {
      print("Regex fallback failed: $e");
    }

    // Unable to parse - return original string
    return errorString;
  }
}
