import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';

/// Prototype of the remote sync screen (P1 extension).
///
/// Nothing is persisted or sent over the network yet: the form only shows
/// which S3 settings will be needed. Keys must end up in the device keychain,
/// never in SharedPreferences.
class SyncScreen extends StatelessWidget {
  const SyncScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;

    Widget field(String label, {bool obscure = false}) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          enabled: false,
          obscureText: obscure,
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.syncTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: colorScheme.tertiaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    Icons.science_outlined,
                    color: colorScheme.onTertiaryContainer,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.syncPrototypeBanner,
                      style: TextStyle(color: colorScheme.onTertiaryContainer),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            l10n.syncServerSection,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          field(l10n.syncEndpoint),
          field(l10n.syncBucket),
          field(l10n.syncRegion),
          field(l10n.syncAccessKey),
          field(l10n.syncSecretKey, obscure: true),
          Text(
            l10n.syncKeysNote,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 24),
          Text(
            l10n.syncRemoteAlbums,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          Text(
            l10n.syncNoRemoteAlbums,
            style: TextStyle(color: colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: null,
                  icon: const Icon(Icons.cloud_upload_outlined),
                  label: Text(l10n.syncPush),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: null,
                  icon: const Icon(Icons.cloud_download_outlined),
                  label: Text(l10n.syncPull),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
