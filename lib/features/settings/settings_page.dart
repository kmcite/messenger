import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:messenger/business/auth_bloc.dart';
import 'package:messenger/business/settings_bloc.dart';
import 'package:messenger/features/settings/settings_section.dart';
import 'package:messenger/features/shared/format_time.dart';
import 'package:messenger/main.dart';
import 'package:package_info_plus/package_info_plus.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _nameController = TextEditingController();
  String? _appVersion;
  int? _boundApplicantId;
  bool _nameDirty = false;

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    final info = await PackageInfo.fromPlatform();
    if (!mounted) return;
    setState(() => _appVersion = '${info.version} (${info.buildNumber})');
  }

  void _bindApplicant(AuthState auth) {
    final applicant = auth.currentApplicant;
    if (applicant == null) return;
    if (_boundApplicantId == applicant.id) return;
    _boundApplicantId = applicant.id;
    _nameController.text = applicant.name;
    _nameDirty = false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  bool _canSaveProfile(AuthState auth) {
    final applicant = auth.currentApplicant;
    if (applicant == null) return false;
    final next = _nameController.text.trim();
    if (next.isEmpty) return false;
    return _nameDirty && next != applicant.name.trim();
  }

  Future<void> _saveProfile() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    context.read<SettingsBloc>().add(DisplayNameChanged(name));
    setState(() => _nameDirty = false);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated')),
    );
  }

  Future<void> _confirmSignOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text(
          'You will need to sign in again to open your chats on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    context.read<AuthBloc>().add(const AuthLogoutRequested());
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SettingsBloc, SettingsState>(
      listenWhen: (previous, current) => previous.darkMode != current.darkMode,
      listener: (context, state) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.darkMode ? 'Dark theme on' : 'Light theme on'),
            duration: const Duration(seconds: 2),
          ),
        );
      },
      builder: (context, settingsState) {
        return BlocBuilder<AuthBloc, AuthState>(
          builder: (context, authState) {
            final applicant = authState.currentApplicant;
            if (applicant == null) {
              return Scaffold(
                appBar: AppBar(title: const Text('Settings')),
                body: const Center(
                  child: Text('Sign in to manage your account'),
                ),
              );
            }

            _bindApplicant(authState);
            final theme = Theme.of(context);
            final initials =
                applicantInitials(applicant.name, applicant.email);
            final displayName = applicant.name.isNotEmpty
                ? applicant.name
                : applicant.email;

            return Scaffold(
              appBar: AppBar(
                title: const Text('Settings'),
              ),
              body: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 32,
                            backgroundColor:
                                theme.colorScheme.primaryContainer,
                            child: Text(
                              initials,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                color: theme.colorScheme.onPrimaryContainer,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  displayName,
                                  style: theme.textTheme.titleLarge,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  applicant.email,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.outline,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SettingsSection(
                    title: 'Profile',
                    subtitle: 'How others see you in chats',
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextField(
                            controller: _nameController,
                            textInputAction: TextInputAction.done,
                            decoration: const InputDecoration(
                              labelText: 'Display name',
                              prefixIcon: Icon(Icons.badge_outlined),
                            ),
                            onSubmitted: (_) {
                              if (_canSaveProfile(authState)) _saveProfile();
                            },
                            onChanged: (_) {
                              if (!_nameDirty) {
                                setState(() => _nameDirty = true);
                              }
                            },
                          ),
                          const SizedBox(height: 12),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.email_outlined),
                            title: const Text('Email'),
                            subtitle: Text(applicant.email),
                          ),
                          Text(
                            'Email cannot be changed here',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.outline,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Align(
                            alignment: Alignment.centerRight,
                            child: FilledButton.icon(
                              onPressed: _canSaveProfile(authState)
                                  ? _saveProfile
                                  : null,
                              icon: const Icon(Icons.save_outlined, size: 20),
                              label: const Text('Save profile'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SettingsSection(
                    title: 'Appearance',
                    child: SwitchListTile(
                      secondary: Icon(
                        settingsState.darkMode
                            ? Icons.dark_mode_outlined
                            : Icons.light_mode_outlined,
                      ),
                      title: const Text('Dark mode'),
                      subtitle: const Text('Saved on this device'),
                      value: settingsState.darkMode,
                      onChanged: (_) => context
                          .read<SettingsBloc>()
                          .add(const DarkModeToggled()),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SettingsSection(
                    title: 'Account',
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.tag_outlined),
                          title: const Text('User ID'),
                          subtitle: Text('${applicant.id}'),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.info_outline),
                          title: const Text('App version'),
                          subtitle: Text(_appVersion ?? 'Loading…'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  FilledButton.icon(
                    onPressed: _confirmSignOut,
                    style: FilledButton.styleFrom(
                      backgroundColor: theme.colorScheme.error,
                      foregroundColor: theme.colorScheme.onError,
                      minimumSize: const Size.fromHeight(48),
                    ),
                    icon: const Icon(Icons.logout),
                    label: const Text('Sign out'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}