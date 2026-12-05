import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final emailController = TextEditingController();
  final pwController = TextEditingController();
  final konfirmasiController = TextEditingController();
  final auth = FirebaseAuth.instance;

  bool _loading = false;
  bool _hidePw = true;

  void tampilPesan(String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
  }

  Future<void> _register() async {
    final email = emailController.text.trim();
    if (email.isEmpty || pwController.text.isEmpty) {
      tampilPesan('Email dan password wajib diisi');
      return;
    }
    if (pwController.text != konfirmasiController.text) {
      tampilPesan('Konfirmasi password tidak sama');
      return;
    }

    setState(() => _loading = true);
    try {
      await auth.createUserWithEmailAndPassword(
        email: email,
        password: pwController.text,
      );

      // Firebase otomatis login setelah register,
      // jadi kita logout agar user diarahkan ke halaman login.
      await auth.signOut();

      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context); // kembali ke halaman Login
      messenger.showSnackBar(
        const SnackBar(content: Text('Registrasi berhasil, silakan login')),
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        tampilPesan('Email sudah digunakan');
      } else if (e.code == 'weak-password') {
        tampilPesan('Password kurang dari 6 karakter');
      } else if (e.code == 'invalid-email') {
        tampilPesan('Format email tidak valid');
      } else {
        tampilPesan(e.message ?? 'Register Gagal');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    pwController.dispose();
    konfirmasiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final warna = Theme.of(context).colorScheme;
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [warna.primary, warna.primaryContainer],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 380),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: warna.primaryContainer,
                        child: Icon(
                          Icons.person_add_alt_1,
                          size: 40,
                          color: warna.primary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Buat Akun',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Isi data di bawah untuk mendaftar',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                      const SizedBox(height: 24),
                      TextField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: pwController,
                        obscureText: _hidePw,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _hidePw ? Icons.visibility_off : Icons.visibility,
                            ),
                            onPressed: () => setState(() => _hidePw = !_hidePw),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: konfirmasiController,
                        obscureText: _hidePw,
                        decoration: const InputDecoration(
                          labelText: 'Konfirmasi Password',
                          prefixIcon: Icon(Icons.lock_reset),
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: FilledButton(
                          onPressed: _loading ? null : _register,
                          child: _loading
                              ? const SizedBox(
                                  height: 22,
                                  width: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : const Text(
                                  'Register',
                                  style: TextStyle(fontSize: 16),
                                ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('Sudah punya akun?'),
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Login'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
