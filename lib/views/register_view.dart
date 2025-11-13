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
  String username = '';
  String password = '';
  bool loading = false;
  String? msg;

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthController>(context, listen: false);
    return Scaffold(
      appBar: AppBar(title: Text('Register')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              if (msg != null) Text(msg!, style: TextStyle(color: Colors.red)),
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
                child: loading ? CircularProgressIndicator(color: Colors.white) : Text('Register'),
                onPressed: () async {
                  final f = _formKey.currentState!;
                  if (!f.validate()) return;
                  f.save();
                  setState(() { loading = true; msg = null; });
                  final ok = await auth.register(username, password);
                  setState(() { loading = false; });
                  if (ok) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Registered. Please login.')));
                    Navigator.of(context).pop();
                  } else {
                    setState(() { msg = 'Username already exists'; });
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
