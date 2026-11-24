import 'package:flutter/material.dart';

import '../../controllers/settings_controller.dart';
import '../../l10n/l10n.dart';
import '../../models/models.dart';
import 'sync_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.controller});

  final SettingsController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.symmetric(vertical: 16),
            children: [
              _SectionHeader(l10n.settingsAppearance),
              ListTile(
                title: Text(l10n.settingsTheme),
                subtitle: Text(l10n.settingsThemeHelp),
                trailing: DropdownButton<ThemeMode>(
                  value: controller.themeMode,
                  onChanged: controller.updateThemeMode,
                  items: [
                    DropdownMenuItem(
                      value: ThemeMode.system,
                      child: Text(l10n.settingsThemeSystem),
                    ),
                    DropdownMenuItem(
                      value: ThemeMode.light,
                      child: Text(l10n.settingsThemeLight),
                    ),
                    DropdownMenuItem(
                      value: ThemeMode.dark,
                      child: Text(l10n.settingsThemeDark),
                    ),
                  ],
                ),
              ),

              const Divider(height: 32),

              _SectionHeader(l10n.settingsMediaStorage),
              SwitchListTile(
                title: Text(l10n.settingsAutoSave),
                subtitle: Text(l10n.settingsAutoSaveHelp),
                value: controller.autoSaveEnabled,
                onChanged: controller.updateAutoSaveEnabled,
              ),
              ListTile(
                title: Text(l10n.settingsImportMode),
                subtitle: Text(l10n.settingsImportModeHelp),
                trailing: DropdownButton<ImageStorageType>(
                  value: controller.defaultImageStorage,
                  onChanged: controller.updateDefaultImageStorage,
                  items: [
                    DropdownMenuItem(
                      value: ImageStorageType.internal,
                      child: Text(l10n.storageCopy),
                    ),
                    DropdownMenuItem(
                      value: ImageStorageType.gallery,
                      child: Text(l10n.storageGalleryLink),
                    ),
                  ],
                ),
              ),

              const Divider(height: 32),

              _SectionHeader(l10n.settingsPinDefaults),
              ListTile(
                title: Text(l10n.settingsPinColor),
                trailing: DropdownButton<PinColor>(
                  value: controller.defaultPinColor,
                  onChanged: controller.updateDefaultPinColor,
                  items: PinColor.values.map((color) {
                    return DropdownMenuItem(
                      value: color,
                      child: Row(
                        children: [
                          Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              color: Color(color.colorValue),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.grey),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(color.label(l10n)),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
              ListTile(
                title: Text(l10n.settingsPinSize),
                trailing: DropdownButton<double>(
                  value: controller.defaultPinSize,
                  onChanged: controller.updateDefaultPinSize,
                  items: const [
                    DropdownMenuItem(value: 1.0, child: Text('x1.0')),
                    DropdownMenuItem(value: 1.5, child: Text('x1.5')),
                    DropdownMenuItem(value: 2.0, child: Text('x2.0')),
                    DropdownMenuItem(value: 2.5, child: Text('x2.5')),
                    DropdownMenuItem(value: 3.0, child: Text('x3.0')),
                  ],
                ),
              ),

              const Divider(height: 32),

              _SectionHeader(l10n.settingsRemote),
              ListTile(
                leading: const Icon(Icons.cloud_sync_outlined),
                title: Text(l10n.settingsSync),
                subtitle: Text(l10n.settingsSyncHelp),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const SyncScreen())),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        label,
        style: TextStyle(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
