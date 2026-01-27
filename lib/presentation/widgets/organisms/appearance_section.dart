import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../utils/responsive.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../providers/theme_provider.dart';
import '../../providers/locale_provider.dart';
import '../molecules/section_title.dart';

class AppearanceSection extends ConsumerWidget {
  const AppearanceSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final padding = context.getResponsivePadding();
    final themeState = ref.watch(themeNotifierProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(title: AppLocalizations.of(context)!.appearance),
        SizedBox(height: padding),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
            ),
          ),
          child: themeState.when(
            data: (isDarkMode) => SwitchListTile(
              title: Text(AppLocalizations.of(context)!.darkMode),
              subtitle: Text(
                AppLocalizations.of(context)!.darkModeDescription,
              ),
              value: isDarkMode,
              onChanged: (value) {
                ref.read(themeNotifierProvider.notifier).setDarkMode(value);
              },
            ),
            loading: () => const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, _) => Padding(
              padding: const EdgeInsets.all(16),
              child: Text('${AppLocalizations.of(context)!.error}: $error'),
            ),
          ),
        ),
        SizedBox(height: padding),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
            ),
          ),
          child: ref.watch(localeNotifierProvider).when(
            data: (locale) => ListTile(
              title: Text(AppLocalizations.of(context)!.language),
              subtitle: Text(
                locale.languageCode == 'es' 
                    ? AppLocalizations.of(context)!.spanish
                    : AppLocalizations.of(context)!.english,
              ),
              trailing: DropdownButton<Locale>(
                value: locale,
                items: [
                  DropdownMenuItem(
                    value: const Locale('es'),
                    child: Text(AppLocalizations.of(context)!.spanish),
                  ),
                  DropdownMenuItem(
                    value: const Locale('en'),
                    child: Text(AppLocalizations.of(context)!.english),
                  ),
                ],
                onChanged: (newLocale) {
                  if (newLocale != null) {
                    ref.read(localeNotifierProvider.notifier).setLocale(newLocale);
                  }
                },
              ),
            ),
            loading: () => const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, _) => Padding(
              padding: const EdgeInsets.all(16),
              child: Text('${AppLocalizations.of(context)!.error}: $error'),
            ),
          ),
        ),
      ],
    );
  }
}
