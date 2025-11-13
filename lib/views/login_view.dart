import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/auth_controller.dart';
import 'register_view.dart';
import 'home_view.dart';

class LoginView extends StatefulWidget {
  const LoginView({Key? key}) : super(key: key);

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  String username = '';
  String password = '';
  bool loading = false;
  String? error;

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthController>(context, listen: false);
    return Scaffold(
      appBar: AppBar(title: Text('Login')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              if (error != null) Text(error!, style: TextStyle(color: Colors.red)),
              TextFormField(
                decoration: InputDecoration(labelText: 'Username'),
                onSaved: (v) => username = v ?? '',
                validator: (v) => (v==null || v.isEmpty) ? 'required' : null,
              ),
              TextFormField(
                decoration: InputDecoration(labelText: 'Password'),
                obscureText: true,
                onSaved: (v) => password = v ?? '',
                validator: (v) => (v==null || v.isEmpty) ? 'required' : null,
              ),
              SizedBox(height: 16),
              ElevatedButton(
                child: loading ? CircularProgressIndicator(color: Colors.white) : Text('Login'),
                onPressed: () async {
                  final f = _formKey.currentState!;
                  if (!f.validate()) return;
                  f.save();
                  setState(() { loading = true; error = null; });
                  final ok = await auth.login(username, password);
                  setState(() { loading = false; });
                  if (ok) {
                    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => HomeView()));
                  } else {
                    setState(() { error = 'Login failed'; });
                  }
                },
              ),
              TextButton(
                child: Text('Register'),
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => RegisterView())),
              )
            ],
          ),
        ),
      ),
    );
  }
}
