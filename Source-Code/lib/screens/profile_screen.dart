import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/local_database.dart';
import '../theme/app_theme.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.themeMode,
    required this.onThemeModeChanged,
    required this.onLogout,
    this.seedColor = AppTheme.seed,
    this.onSeedColorChanged,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final VoidCallback onLogout;
  final Color seedColor;
  final ValueChanged<Color>? onSeedColorChanged;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _db = LocalDatabase();
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  bool _cloudSyncEnabled = false;
  bool _reminderEnabled = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 9, minute: 0);
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final profile = await _db.loadProfile();
    if (!mounted) return;
    if (profile != null) {
      _nameCtrl.text = profile.name;
      _emailCtrl.text = profile.email;
      _phoneCtrl.text = profile.phone;
    }
    setState(() => _loading = false);
  }

  Future<void> _saveProfile() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await _db.saveProfile(
      UserProfile(
        name: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Settings')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Edit Profile',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _nameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Full Name',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Name is required'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _phoneCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Phone Number',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.phone_outlined),
                        ),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: _saveProfile,
                          icon: const Icon(Icons.save_outlined),
                          label: const Text('Save Profile'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Account Settings',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.palette_outlined),
                        title: const Text('Theme'),
                        trailing: DropdownButton<ThemeMode>(
                          value: widget.themeMode,
                          underline: const SizedBox.shrink(),
                          onChanged: (mode) {
                            if (mode != null) widget.onThemeModeChanged(mode);
                          },
                          items: const [
                            DropdownMenuItem(
                              value: ThemeMode.system,
                              child: Text('System'),
                            ),
                            DropdownMenuItem(
                              value: ThemeMode.light,
                              child: Text('Light'),
                            ),
                            DropdownMenuItem(
                              value: ThemeMode.dark,
                              child: Text('Dark'),
                            ),
                          ],
                        ),
                      ),
                      if (widget.onSeedColorChanged != null)
                        ListTile(
                          leading: const Icon(Icons.color_lens_outlined),
                          title: const Text('Color Theme'),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Wrap(
                              spacing: 8,
                              children: AppTheme.premiumSeeds.entries.map((e) {
                                final selected = e.value == widget.seedColor;
                                return ChoiceChip(
                                  label: Text(e.key),
                                  selected: selected,
                                  selectedColor:
                                      e.value.withValues(alpha: 0.22),
                                  onSelected: (_) =>
                                      widget.onSeedColorChanged!(e.value),
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      SwitchListTile(
                        secondary: const Icon(Icons.cloud_sync_outlined),
                        title: const Text('Cloud Sync (Firebase)'),
                        subtitle: const Text('Sync assessments & profile'),
                        value: _cloudSyncEnabled,
                        onChanged: (v) => setState(() => _cloudSyncEnabled = v),
                      ),
                      if (widget.onSeedColorChanged != null)
                        ListTile(
                          leading: const Icon(Icons.color_lens_outlined),
                          title: const Text('Color Theme'),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Wrap(
                              spacing: 8,
                              children: AppTheme.premiumSeeds.entries.map((e) {
                                final selected = e.value == widget.seedColor;
                                return ChoiceChip(
                                  label: Text(e.key),
                                  selected: selected,
                                  selectedColor:
                                      e.value.withValues(alpha: 0.22),
                                  onSelected: (_) =>
                                      widget.onSeedColorChanged!(e.value),
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      SwitchListTile(
                        secondary: const Icon(Icons.notifications_active_outlined),
                        title: const Text('Pending Action Reminders'),
                        subtitle: Text(
                          _reminderEnabled
                              ? 'Daily reminder at ${_reminderTime.format(context)}'
                              : 'Off',
                        ),
                        value: _reminderEnabled,
                        onChanged: (v) async {
                          setState(() => _reminderEnabled = v);
                          final prefs = await SharedPreferences.getInstance();
                          await prefs.setBool('checkora_reminder_enabled', v);
                        },
                      ),
                      if (_reminderEnabled)
                        ListTile(
                          leading: const Icon(Icons.schedule_outlined),
                          title: const Text('Reminder Time'),
                          trailing: Text(_reminderTime.format(context)),
                          onTap: () async {
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: _reminderTime,
                            );
                            if (picked != null && mounted) {
                              setState(() => _reminderTime = picked);
                              final prefs =
                                  await SharedPreferences.getInstance();
                              await prefs.setInt(
                                'checkora_reminder_hour',
                                picked.hour,
                              );
                              await prefs.setInt(
                                'checkora_reminder_minute',
                                picked.minute,
                              );
                            }
                          },
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.emergencyRed,
                    side: const BorderSide(color: AppTheme.emergencyRed),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onLogout();
                  },
                  icon: const Icon(Icons.logout),
                  label: const Text('Logout'),
                ),
              ],
            ),
    );
  }
}
