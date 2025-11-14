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
  final TextEditingController _passwordController = TextEditingController();

  String username = '';
  String password = '';
  String repassword = '';
  bool loading = false;
  String? msg;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthController>(context, listen: false);

    final Color primaryColor = Theme.of(context).primaryColor;
    final Color darkBgColor = Theme.of(context).scaffoldBackgroundColor;
    final Color textColor =
        Theme.of(context).textTheme.bodyLarge?.color ?? Colors.white;

    final InputBorder focusedBorderStyle = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: primaryColor, width: 2),
    );
    final InputBorder enabledBorderStyle = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: textColor.withOpacity(0.3), width: 1),
    );
    final InputBorder errorBorderStyle = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: Colors.red, width: 2),
    );

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [primaryColor.withOpacity(0.1), darkBgColor],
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
                    color: primaryColor,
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
                          const SizedBox(height: 24),
                          if (msg != null)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: Text(msg!,
                                  style: const TextStyle(
                                      color: Colors.red,
                                      fontWeight: FontWeight.w500)),
                            ),
                          TextFormField(
                            style: TextStyle(color: textColor),
                            decoration: InputDecoration(
                              labelText: 'Username',
                              labelStyle:
                                  TextStyle(color: textColor.withOpacity(0.7)),
                              prefixIcon: Icon(Icons.person_add_alt_1_outlined,
                                  color: textColor.withOpacity(0.7)),
                              contentPadding: const EdgeInsets.symmetric(
                                  vertical: 12, horizontal: 16),
                              border: enabledBorderStyle,
                              enabledBorder: enabledBorderStyle,
                              focusedBorder: focusedBorderStyle,
                              errorBorder: errorBorderStyle,
                              focusedErrorBorder: errorBorderStyle,
                            ),
                            onSaved: (v) => username = v ?? '',
                            validator: (v) =>
                                (v == null || v.isEmpty) ? 'required' : null,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _passwordController,
                            style: TextStyle(color: textColor),
                            decoration: InputDecoration(
                              labelText: 'Password',
                              labelStyle:
                                  TextStyle(color: textColor.withOpacity(0.7)),
                              prefixIcon: Icon(Icons.lock_open_outlined,
                                  color: textColor.withOpacity(0.7)),
                              contentPadding: const EdgeInsets.symmetric(
                                  vertical: 12, horizontal: 16),
                              border: enabledBorderStyle,
                              enabledBorder: enabledBorderStyle,
                              focusedBorder: focusedBorderStyle,
                              errorBorder: errorBorderStyle,
                              focusedErrorBorder: errorBorderStyle,
                            ),
                            obscureText: true,
                            onSaved: (v) => password = v ?? '',
                            validator: (v) =>
                                (v == null || v.isEmpty) ? 'required' : null,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            style: TextStyle(color: textColor),
                            decoration: InputDecoration(
                              labelText: 'Confirm Password',
                              labelStyle:
                                  TextStyle(color: textColor.withOpacity(0.7)),
                              prefixIcon: Icon(Icons.lock_open_outlined,
                                  color: textColor.withOpacity(0.7)),
                              contentPadding: const EdgeInsets.symmetric(
                                  vertical: 12, horizontal: 16),
                              border: enabledBorderStyle,
                              enabledBorder: enabledBorderStyle,
                              focusedBorder: focusedBorderStyle,
                              errorBorder: errorBorderStyle,
                              focusedErrorBorder: errorBorderStyle,
                            ),
                            obscureText: true,
                            onSaved: (v) => repassword = v ?? '',
                            validator: (v) {
                              if (v == null || v.isEmpty) {
                                return 'required';
                              }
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
                              child: loading
                                  ? const CircularProgressIndicator(
                                      color: Colors.white, strokeWidth: 2)
                                  : const Text('Register',
                                      style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold)),
                              onPressed: () async {
                                final f = _formKey.currentState!;
                                if (!f.validate()) return;
                                f.save();

                                setState(() {
                                  loading = true;
                                  msg = null;
                                });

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
                            child: const Text('Already have an account? Login'),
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
