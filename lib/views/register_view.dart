import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/auth_controller.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({Key? key}) : super(key: key);

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final _formKey = GlobalKey<FormState>();
  // Gunakan Controller untuk mengakses nilai password saat validasi repassword
  final TextEditingController _passwordController = TextEditingController();

  String username = '';
  String password = '';
  String repassword = ''; // Variabel baru untuk confirm password
  bool loading = false;
  String? msg;

  @override
  void dispose() {
    _passwordController.dispose(); // Wajib dispose controller
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthController>(context, listen: false);

    // UI Mirip LoginView
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.indigo.withOpacity(0.1), Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'MyAnimeArchive',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                const SizedBox(height: 40),
                Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15)),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Create Account',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: Theme.of(context).primaryColor,
                            ),
                          ),
                          const SizedBox(height: 24),
                          if (msg != null)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: Text(msg!,
                                  style: const TextStyle(
                                      color: Colors.red,
                                      fontWeight: FontWeight.w500)),
                            ),
                          // Username
                          TextFormField(
                            decoration: InputDecoration(
                              labelText: 'Username',
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8)),
                              prefixIcon:
                                  const Icon(Icons.person_add_alt_1_outlined),
                              contentPadding: const EdgeInsets.symmetric(
                                  vertical: 12, horizontal: 16),
                            ),
                            onSaved: (v) => username = v ?? '',
                            validator: (v) =>
                                (v == null || v.isEmpty) ? 'required' : null,
                          ),
                          const SizedBox(height: 16),
                          // Password
                          TextFormField(
                            controller:
                                _passwordController, // Digunakan untuk perbandingan
                            decoration: InputDecoration(
                              labelText: 'Password',
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8)),
                              prefixIcon: const Icon(Icons.lock_open_outlined),
                              contentPadding: const EdgeInsets.symmetric(
                                  vertical: 12, horizontal: 16),
                            ),
                            obscureText: true,
                            onSaved: (v) => password = v ?? '',
                            validator: (v) =>
                                (v == null || v.isEmpty) ? 'required' : null,
                          ),
                          const SizedBox(height: 16),
                          // Confirm Password (BARU)
                          TextFormField(
                            decoration: InputDecoration(
                              labelText: 'Confirm Password',
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8)),
                              prefixIcon: const Icon(Icons.lock_open_outlined),
                              contentPadding: const EdgeInsets.symmetric(
                                  vertical: 12, horizontal: 16),
                            ),
                            obscureText: true,
                            onSaved: (v) => repassword = v ?? '',
                            validator: (v) {
                              if (v == null || v.isEmpty) {
                                return 'required';
                              }
                              // Logika Validasi Kecocokan
                              if (v != _passwordController.text) {
                                return 'Passwords do not match';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Theme.of(context).primaryColor,
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8)),
                                elevation: 5,
                              ),
                              child: loading
                                  ? const CircularProgressIndicator(
                                      color: Colors.white, strokeWidth: 2)
                                  : const Text('Register',
                                      style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold)),
                              onPressed: () async {
                                final f = _formKey.currentState!;
                                if (!f.validate())
                                  return; // Validasi akan mencakup kecocokan password
                                f.save();

                                setState(() {
                                  loading = true;
                                  msg = null;
                                });

                                // Panggil register dengan password utama
                                final ok =
                                    await auth.register(username, password);

                                setState(() {
                                  loading = false;
                                });
                                if (ok) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                          content: Text(
                                              'Registered. Please login.')));
                                  Navigator.of(context).pop();
                                } else {
                                  setState(() {
                                    msg = 'Username already exists';
                                  });
                                }
                              },
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextButton(
                            child: Text(
                              'Sudah punya akun?Login',
                              style: TextStyle(
                                  color: Theme.of(context).primaryColor,
                                  fontWeight: FontWeight.w600),
                            ),
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
