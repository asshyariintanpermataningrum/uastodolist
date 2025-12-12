// lib/pages/login_page.dart
import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  bool _isRegister = false;
  bool _loading = false;
  String _error = '';

  final _auth = AuthService();

  Future<void> _submit() async {
    setState(() {
      _loading = true;
      _error = '';
    });

    try {
      if (_isRegister) {
        await _auth.signUpWithEmail(_emailCtrl.text.trim(), _passCtrl.text.trim(), _nameCtrl.text.trim());
      } else {
        await _auth.signInEmailPassword(_emailCtrl.text.trim(), _passCtrl.text.trim());
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _google() async {
    setState(() => _error = '');
    try {
      final res = await _auth.signInWithGoogle();
      if (res == null) {
        setState(() => _error = 'Google sign-in dibatalkan');
      }
    } catch (e) {
      setState(() => _error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login / Register')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            if (_error.isNotEmpty) Text(_error, style: TextStyle(color: Colors.red)),
            if (_isRegister)
              TextField(controller: _nameCtrl, decoration: InputDecoration(labelText: 'Nama Lengkap')),
            TextField(controller: _emailCtrl, decoration: InputDecoration(labelText: 'Email')),
            TextField(controller: _passCtrl, decoration: InputDecoration(labelText: 'Password'), obscureText: true),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _submit,
                child: _loading ? CircularProgressIndicator(color: Colors.white) : Text(_isRegister ? 'Buat akun' : 'Masuk'),
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _google,
              icon: Icon(Icons.login),
              label: Text('Masuk dengan Google'),
            ),
            TextButton(
              onPressed: () => setState(() => _isRegister = !_isRegister),
              child: Text(_isRegister ? 'Sudah punya akun? Masuk' : 'Buat akun baru'),
            ),
          ],
        ),
      ),
    );
  }
}
