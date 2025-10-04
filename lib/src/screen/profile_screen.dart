import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:warranty_keeper/src/providers/auth_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadExisting();
  }

  void _loadExisting() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    await auth.fetchProfile();
    final user = auth.user;
    if (user != null) {
      _nameCtrl.text = user.name;
      _emailCtrl.text = user.email;
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Update Profile')),
      body: Form(
        child: Column(
          children: [
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _emailCtrl,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            const SizedBox(height: 20),
            _loading
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: () async {
                      setState(() => _loading = true);
                      final ok = await auth.updateProfile(
                        name: _nameCtrl.text.trim(),
                        email: _emailCtrl.text.trim(),
                      );
                      setState(() => _loading = false);
                      if (ok) {
                        Navigator.of(context).pop(true);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Update failed')),
                        );
                      }
                    },
                    child: const Text('Save'),
                  ),
          ],
        ),
      ),
    );
  }
}
