import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/settings_providers.dart';
import '../../../core/providers/supabase_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(settingsNotifierProvider);
    final user = ref.watch(currentUserProvider);
    final appVersionAsync = ref.watch(appVersionProvider);
    final currentUser = user;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        elevation: 0,
      ),
      body: settingsAsync.when(
        data: (settings) {
          final isDarkMode = settings?.darkMode ?? false;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              // Theme status header
              Container(
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDarkMode
                      ? [
                          theme.colorScheme.primaryContainer.withOpacity(0.3),
                          theme.colorScheme.secondaryContainer.withOpacity(0.2),
                        ]
                      : [
                          theme.colorScheme.primaryContainer.withOpacity(0.5),
                          theme.colorScheme.secondaryContainer.withOpacity(0.3),
                        ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: theme.colorScheme.outline.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isDarkMode ? Icons.dark_mode : Icons.light_mode,
                        color: theme.colorScheme.onPrimaryContainer,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isDarkMode ? 'Dark Mode Active' : 'Light Mode Active',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isDarkMode 
                              ? 'Easy on your eyes in low light'
                              : 'Bright and clear interface',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              _SettingsSection(
                title: 'Appearance',
                tiles: [
                  SwitchListTile(
                    secondary: Icon(
                      isDarkMode ? Icons.dark_mode : Icons.light_mode,
                      color: isDarkMode 
                        ? theme.colorScheme.primary 
                        : theme.colorScheme.primary,
                    ),
                    title: Text(
                      'Dark mode',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    subtitle: Text(
                      isDarkMode 
                        ? 'Dark theme is active' 
                        : 'Light theme is active',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    value: isDarkMode,
                    onChanged: currentUser == null
                        ? null
                        : (value) {
                            ref
                                .read(settingsNotifierProvider.notifier)
                                .updateDarkMode(
                                  userId: currentUser.id,
                                  isDarkMode: value,
                                );
                          },
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _SettingsSection(
                title: 'General',
                tiles: [
                  ListTile(
                    leading: Icon(
                      Icons.info_outline,
                      color: theme.colorScheme.primary,
                    ),
                    title: Text(
                      'App version',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    trailing: _AppVersionText(appVersionAsync: appVersionAsync),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _SettingsSection(
                title: 'Account',
                tiles: [
                  ListTile(
                    leading: Icon(
                      Icons.person_outline,
                      color: theme.colorScheme.primary,
                    ),
                    title: Text(
                      'Signed in as',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    subtitle: Text(
                      currentUser?.email ?? 'Not signed in',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  ListTile(
                    leading: Icon(
                      Icons.logout,
                      color: theme.colorScheme.error,
                    ),
                    title: Text(
                      'Sign out',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.error,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    onTap: currentUser == null
                        ? null
                        : () async {
                            final confirmed = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Sign out'),
                                content: const Text(
                                  'Are you sure you want to sign out?',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, false),
                                    child: const Text('Cancel'),
                                  ),
                                  ElevatedButton(
                                    onPressed: () =>
                                        Navigator.pop(context, true),
                                    child: const Text('Sign out'),
                                  ),
                                ],
                              ),
                            );
                            if (confirmed == true) {
                              final service =
                                  ref.read(supabaseServiceProvider);
                              await service.signOut();
                            }
                          },
                  ),
                ],
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }

}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({
    required this.title,
    required this.tiles,
  });

  final String title;
  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            title.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.6,
            ),
          ),
        ),
        const SizedBox(height: 8),
        ListTileTheme(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          minVerticalPadding: 12,
          child: Card(
            margin: EdgeInsets.zero,
            elevation: isDarkMode ? 2 : 0,
            shadowColor: isDarkMode 
              ? Colors.black.withOpacity(0.4) 
              : Colors.transparent,
            color: isDarkMode 
              ? theme.colorScheme.surfaceContainerLow 
              : theme.colorScheme.surfaceContainerLowest,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: isDarkMode 
                  ? theme.colorScheme.outline.withOpacity(0.2)
                  : theme.colorScheme.outlineVariant,
                width: isDarkMode ? 0.5 : 1,
              ),
            ),
            child: Column(
              children: _withDividers(
                tiles
                    .map(
                      (tile) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: tile,
                      ),
                    )
                    .toList(),
                context,
              ),
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _withDividers(List<Widget> children, BuildContext context) {
    if (children.isEmpty) return [];
    final theme = Theme.of(context);
    final widgets = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      widgets.add(children[i]);
      if (i != children.length - 1) {
        widgets.add(Divider(
          height: 1,
          thickness: 1,
          color: theme.colorScheme.outlineVariant.withOpacity(0.3),
        ));
      }
    }
    return widgets;
  }
}

class _AppVersionText extends StatelessWidget {
  const _AppVersionText({
    required this.appVersionAsync,
  });

  final AsyncValue<String> appVersionAsync;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return appVersionAsync.when(
      data: (version) => Text(
        version,
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      loading: () => Text(
        '—',
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      error: (_, __) => Text(
        'Unavailable',
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

