import 'package:flutter/material.dart';
import '../presenters/auth_presenter.dart';
import 'login_screen.dart';
import 'profile_screen.dart';

final ValueNotifier<Color> appThemeColor = ValueNotifier<Color>(Colors.blue);
final ValueNotifier<bool> appDarkMode = ValueNotifier<bool>(false);

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final AuthPresenter _presenter = AuthPresenter();

  static const List<MapEntry<String, Color>> _themeColors = [
    MapEntry('Blue', Colors.blue),
    MapEntry('Indigo', Colors.indigo),
    MapEntry('Teal', Colors.teal),
    MapEntry('Green', Colors.green),
    MapEntry('Purple', Colors.purple),
    MapEntry('Pink', Colors.pink),
    MapEntry('Orange', Colors.orange),
    MapEntry('Red', Colors.red),
  ];

  Future<void> _openProfile() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ProfileScreen()),
    );
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _logout() async {
    await _presenter.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final displayName = _presenter.getCurrentUserName();
    final email = _presenter.getCurrentUserEmail() ?? 'Not signed in';
    final photoUrl = _presenter.getCurrentUserPhotoUrl();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 1. Profile Navigation Card
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              leading: ProfileScreen.buildAvatar(photoUrl, radius: 26),
              title: Text(
                (displayName != null && displayName.trim().isNotEmpty)
                    ? displayName
                    : 'Set up your profile',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(email),
              trailing: const Icon(Icons.chevron_right),
              onTap: _openProfile,
            ),
          ),
          const SizedBox(height: 16),

          // 2. App Theme (8 Colors + Dark Mode)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'App Theme',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  ValueListenableBuilder<Color>(
                    valueListenable: appThemeColor,
                    builder: (context, selectedColor, _) {
                      return Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: _themeColors.map((entry) {
                          final isSelected = selectedColor == entry.value;
                          return InkWell(
                            borderRadius: BorderRadius.circular(24),
                            onTap: () => appThemeColor.value = entry.value,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: entry.value,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isSelected
                                          ? Theme.of(context)
                                              .colorScheme
                                              .onSurface
                                          : Colors.transparent,
                                      width: 3,
                                    ),
                                  ),
                                  child: isSelected
                                      ? const Icon(
                                          Icons.check,
                                          color: Colors.white,
                                          size: 20,
                                        )
                                      : null,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  entry.key,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                  const Divider(height: 24),
                  ValueListenableBuilder<bool>(
                    valueListenable: appDarkMode,
                    builder: (context, isDark, _) {
                      return SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Dark Mode'),
                        secondary: const Icon(Icons.dark_mode_outlined),
                        value: isDark,
                        onChanged: (val) => appDarkMode.value = val,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // 3. Logout Button
          ElevatedButton.icon(
            onPressed: _logout,
            icon: const Icon(Icons.logout),
            label: const Text('Logout'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      
                      const SizedBox(width: 8),
                      const Text(
                        'Data Attribution',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Software Engineer Jobs & Salaries 2024',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    'Created by Emre Öksüz on Kaggle',
                    style: TextStyle(
                      fontSize: 13,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const Divider(height: 20),
                  const Text(
                    'AI Job Impact & Salary Dataset (2015–2035)',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    'Created by Shreyash Gade on Kaggle',
                    style: TextStyle(
                      fontSize: 13,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}