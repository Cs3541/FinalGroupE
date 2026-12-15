import 'package:flutter/material.dart';
import '../presenters/auth_presenter.dart';

class AvatarOption {
  const AvatarOption({
    required this.id,
    required this.icon,
    required this.color,
  });

  final String id;
  final IconData icon;
  final Color color;
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  static const List<AvatarOption> avatarOptions = [
    AvatarOption(id: 'avatar_0', icon: Icons.person, color: Colors.blue),
    AvatarOption(id: 'avatar_1', icon: Icons.rocket_launch, color: Colors.indigo),
    AvatarOption(id: 'avatar_2', icon: Icons.code, color: Colors.teal),
    AvatarOption(id: 'avatar_3', icon: Icons.psychology, color: Colors.purple),
    AvatarOption(id: 'avatar_4', icon: Icons.analytics, color: Colors.orange),
    AvatarOption(id: 'avatar_5', icon: Icons.school, color: Colors.green),
    AvatarOption(id: 'avatar_6', icon: Icons.bolt, color: Colors.amber),
    AvatarOption(id: 'avatar_7', icon: Icons.star, color: Colors.pink),
  ];

  static Widget buildAvatar(String? photoUrl, {double radius = 24}) {
    final option = avatarOptions.firstWhere(
      (item) => item.id == photoUrl,
      orElse: () => avatarOptions.first,
    );
    return CircleAvatar(
      radius: radius,
      backgroundColor: option.color.withValues(alpha: 0.15),
      child: Icon(option.icon, size: radius * 1.1, color: option.color),
    );
  }

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthPresenter _presenter = AuthPresenter();
  late final TextEditingController _nameController;
  late String _selectedAvatarId;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: _presenter.getCurrentUserName() ?? '',
    );
    _selectedAvatarId =
        _presenter.getCurrentUserPhotoUrl() ?? ProfileScreen.avatarOptions.first.id;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    final trimmedName = _nameController.text.trim();
    if (trimmedName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a display name.')),
      );
      return;
    }

    setState(() => _isSaving = true);
    final error = await _presenter.updateProfile(
      displayName: trimmedName,
      photoUrl: _selectedAvatarId,
    );
    if (!mounted) return;
    setState(() => _isSaving = false);

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update profile: $error')),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated.')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final email = _presenter.getCurrentUserEmail() ?? 'Unknown email';

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: ProfileScreen.buildAvatar(_selectedAvatarId, radius: 48),
            ),
            const SizedBox(height: 16),
            const Text(
              'Choose Profile Picture',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: ProfileScreen.avatarOptions.map((option) {
                final isSelected = option.id == _selectedAvatarId;
                return InkWell(
                  borderRadius: BorderRadius.circular(32),
                  onTap: () => setState(() => _selectedAvatarId = option.id),
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected
                            ? Theme.of(context).colorScheme.primary
                            : Colors.transparent,
                        width: 2.5,
                      ),
                    ),
                    child: ProfileScreen.buildAvatar(option.id, radius: 24),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            TextFormField(
              initialValue: email,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.email_outlined),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Display Name',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.badge_outlined),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _isSaving ? null : _saveProfile,
              icon: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check),
              label: Text(_isSaving ? 'Saving...' : 'Save Changes'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
            ),
          ],
        ),
      ),
    );
  }
}