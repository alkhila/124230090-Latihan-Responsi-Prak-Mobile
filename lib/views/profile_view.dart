import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/auth_controller.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({Key? key}) : super(key: key);

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  String username = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() async {
    final auth = Provider.of<AuthController>(context, listen: false);
    final u = await auth.currentUsername();
    setState(() { username = u ?? ''; });
  }

  void _logout() async {
    final auth = Provider.of<AuthController>(context, listen: false);
    await auth.logout();
    Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Profile'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            CircleAvatar(radius: 48, child: Icon(Icons.person, size: 48)),
            SizedBox(height: 12),
            Text('Your Name', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 4),
            Text('NIM: 000000'),
            SizedBox(height: 12),
            Row(
              children: [
                Text('Username:', style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(width: 8),
                Text(username),
              ],
            ),
            SizedBox(height: 24),
            ElevatedButton.icon(onPressed: () async {
              final auth = Provider.of<AuthController>(context, listen: false);
              await auth.logout();
              Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
            }, icon: Icon(Icons.logout), label: Text('Logout')),
          ],
        ),
      ),
    );
  }
}
