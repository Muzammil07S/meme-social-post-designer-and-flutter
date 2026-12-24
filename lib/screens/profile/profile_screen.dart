import 'package:flutter/material.dart';
import '../../routes/app_routes.dart';
import '../../services/supabase_service.dart';
import '../designs/my_designs_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameController = TextEditingController(text: 'Muzammil (Lead Developer)');
  final _bioController = TextEditingController(text: 'CSC303 Mobile App Developer | Meme Creator');
  bool _isLoading = false;
  String? _email;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final user = SupabaseService.currentUser;
    if (user != null) {
      setState(() {
        _email = user.email;
      });
      final profile = await SupabaseService.getProfile();
      if (profile != null && mounted) {
        setState(() {
          if (profile['username'] != null) {
            _nameController.text = profile['username'];
          }
          if (profile['bio'] != null) {
            _bioController.text = profile['bio'];
          }
        });
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!SupabaseService.isLoggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login to save profile to Supabase!')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      await SupabaseService.updateProfile(
        username: _nameController.text.trim(),
        bio: _bioController.text.trim(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Profile updated in Supabase: ${_nameController.text}')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update profile: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final count = MyDesignsScreen.designs.length;
    final isLoggedIn = SupabaseService.isLoggedIn;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Account / Profile'),
        actions: [
          if (isLoggedIn)
            IconButton(
              icon: const Icon(Icons.logout),
              tooltip: 'Logout',
              onPressed: () async {
                await SupabaseService.signOut();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Logged out successfully')),
                );
                Navigator.pushReplacementNamed(context, AppRoutes.auth);
              },
            )
          else
            TextButton.icon(
              icon: const Icon(Icons.login, color: Colors.white),
              label: const Text('Login', style: TextStyle(color: Colors.white)),
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.auth);
              },
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            Center(
              child: Stack(
                children: [
                  const CircleAvatar(
                    radius: 50,
                    backgroundColor: Color(0xFF00897B),
                    child: Icon(Icons.person, size: 50, color: Colors.white),
                  ),
                  if (isLoggedIn)
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.check, size: 16, color: Colors.white),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (_email != null)
              Center(
                child: Text(
                  _email!,
                  style: const TextStyle(color: Colors.grey, fontSize: 14),
                ),
              ),
            const SizedBox(height: 12),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.teal.shade50,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Total Saved Designs: $count',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF00897B)),
                ),
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'User Name',
                prefixIcon: Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _bioController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Bio',
                prefixIcon: Icon(Icons.info_outline),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 48,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00897B),
                  foregroundColor: Colors.white,
                ),
                icon: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Icon(Icons.cloud_upload),
                onPressed: _isLoading ? null : _saveProfile,
                label: const Text('Save Profile to Supabase'),
              ),
            ),
            const SizedBox(height: 16),
            if (!isLoggedIn)
              OutlinedButton.icon(
                icon: const Icon(Icons.login),
                label: const Text('Login / Sign Up for Cloud Sync'),
                onPressed: () => Navigator.pushNamed(context, AppRoutes.auth),
              ),
          ],
        ),
      ),
    );
  }
}
