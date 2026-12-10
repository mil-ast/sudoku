import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../widgets/app_logo.dart';

const repositoryUrl = 'https://github.com/mil-ast/sudoku';

/// Публичная копия файла LICENSE в репозитории.
const licenseUrl = 'https://github.com/mil-ast/sudoku/blob/main/LICENSE';

class const AboutScreen({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final muted = Theme.of(context).textTheme.bodyLarge
        ?.copyWith(color: scheme.onSurfaceVariant);

    return Scaffold(
      appBar: AppBar(title: const Text('Об игре')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
              children: [
                const Center(child: AppLogo(size: 88)),
                const SizedBox(height: 20),
                Text(
                  'Это опенсорс-проект. Игра бесплатная и без рекламы.',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600, height: 1.4),
                ),
                const SizedBox(height: 24),
                Text('Исходный код лежит в репозитории', style: muted),
                const SizedBox(height: 4),
                _ExternalLink(
                  label: repositoryUrl,
                  uri: Uri.parse(repositoryUrl),
                ),
                const SizedBox(height: 24),
                Text(
                  'Лицензия — GNU Affero General Public License, версия 3.',
                  style: muted,
                ),
                const SizedBox(height: 4),
                _ExternalLink(label: licenseUrl, uri: Uri.parse(licenseUrl)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class const _ExternalLink({required final String label, required final Uri uri})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Align(
      alignment: Alignment.centerLeft,
      child: InkWell(
        onTap: () => _open(context, uri),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: scheme.primary,
              decoration: TextDecoration.underline,
              decorationColor: scheme.primary,
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _open(BuildContext context, Uri uri) async {
  final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (opened || !context.mounted) return;
  ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text('Не удалось открыть $uri')));
}
