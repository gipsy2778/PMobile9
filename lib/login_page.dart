import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _auth = FirebaseAuth.instance;

  bool _loading = false;
  String? errorMessage; 

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  bool _validateInput() {
    if (_emailController.text.trim().isEmpty ||
        _passwordController.text.trim().isEmpty) {
      setState(() {
        errorMessage = "Email dan Password wajib diisi.";
      });
      return false;
    }
    return true;
  }

  void _setFirebaseError(FirebaseAuthException e) {
    String msg = "Terjadi kesalahan.";

    if (e.code == "user-not-found") msg = "Email tidak terdaftar.";
    if (e.code == "wrong-password") msg = "Password salah.";
    if (e.code == "invalid-credential") msg = "Email atau password salah.";
    if (e.code == "email-already-in-use") msg = "Email sudah digunakan.";
    if (e.code == "weak-password") msg = "Password terlalu lemah (Minimal 6 Karakter).";
    if (e.code == "invalid-email") msg = "Format email tidak valid.";

    setState(() {
      errorMessage = msg;
    });
  }

  Future<void> _login() async {
    if (!_validateInput()) return;

    setState(() {
      _loading = true;
      errorMessage = null;
    });

    try {
      await _auth.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
    } on FirebaseAuthException catch (e) {
      _setFirebaseError(e);
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _register() async {
    if (!_validateInput()) return;

    setState(() {
      _loading = true;
      errorMessage = null;
    });

    try {
      await _auth.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
    } on FirebaseAuthException catch (e) {
      _setFirebaseError(e);
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Login / Register"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            if (errorMessage != null)
              Container(
                padding: const EdgeInsets.all(12),
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 15),
                decoration: BoxDecoration(
                  color: Colors.red.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: "Email",
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
            ),

            const SizedBox(height: 15),

            TextField(
              controller: _passwordController,
              decoration: const InputDecoration(
                labelText: "Password",
                border: OutlineInputBorder(),
              ),
              obscureText: true,
            ),

            const SizedBox(height: 20),

            if (_loading)
              const CircularProgressIndicator()
            else
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: _register,
                    child: const Text("Register"),
                  ),
                  const SizedBox(width: 20),
                  ElevatedButton(
                    onPressed: _login,
                    child: const Text("Login"),
                  ),
                ],
              )
          ],
        ),
      ),
    );
  }
}