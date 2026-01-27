import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../config/routes.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../../utils/responsive.dart';
import '../../../utils/validators.dart';
import '../../providers/auth_provider.dart';
import '../../providers/repositories_provider.dart';
import '../molecules/section_title.dart';
import '../molecules/account_info_card.dart';
import '../atoms/primary_button.dart';

class AccountSection extends ConsumerWidget {
  final dynamic userEntity;

  const AccountSection({
    super.key,
    this.userEntity,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final padding = context.getResponsivePadding();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(title: AppLocalizations.of(context)!.account),
        SizedBox(height: padding),
        AccountInfoCard(userEntity: userEntity),
        SizedBox(height: padding * 2),

        // GDPR - Exportar datos
        SectionTitle(title: AppLocalizations.of(context)!.myData),
        SizedBox(height: padding),
        PrimaryButton(
          text: AppLocalizations.of(context)!.exportMyData,
          onPressed: () => _exportData(context, ref),
          backgroundColor: Colors.blue,
        ),
        SizedBox(height: padding),

        // GDPR - Eliminar datos
        PrimaryButton(
          text: AppLocalizations.of(context)!.deleteMyAccount,
          onPressed: () => _showDeleteConfirmation(context, ref),
          backgroundColor: Colors.orange,
        ),
        SizedBox(height: padding * 2),

        PrimaryButton(
          text: AppLocalizations.of(context)!.signOut,
          onPressed: () async {
            final authNotifier = ref.read(authNotifierProvider.notifier);
            await authNotifier.signOut();
            if (context.mounted) {
              Navigator.pushReplacementNamed(context, AppRoutes.login);
            }
          },
          backgroundColor: Colors.red,
        ),
      ],
    );
  }

  Future<void> _exportData(BuildContext context, WidgetRef ref) async {
    final userId = userEntity?.uid;
    if (userId == null) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final dataRepository = ref.read(dataRepositoryProvider);
      final data = await dataRepository.exportAllUserData(userId);
      final jsonString = const JsonEncoder.withIndent('  ').convert(data);

      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/mis_datos_wellness.json');
      await file.writeAsString(jsonString);

      if (context.mounted) {
        Navigator.pop(context);
        final l10n = AppLocalizations.of(context)!;
        await Share.shareXFiles(
          [XFile(file.path)],
          subject: l10n.myWellnessData,
        );
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context);
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.errorExportingData(e.toString()))),
        );
      }
    }
  }

  void _showDeleteConfirmation(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteAccount),
        content: Text(l10n.deleteAccountConfirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _confirmDeleteWithPassword(context, ref);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(l10n.deleteAccount),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteWithPassword(BuildContext context, WidgetRef ref) {
    final passwordController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.confirmDeletion),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.enterPasswordToConfirm),
              const SizedBox(height: 16),
              TextFormField(
                controller: passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: l10n.password,
                  border: const OutlineInputBorder(),
                ),
                validator: (value) => Validators.validatePassword(value, context),
                autofocus: true,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () async {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.pop(context);
                await _deleteAccount(context, ref, passwordController.text);
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(l10n.deletePermanently),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteAccount(
    BuildContext context,
    WidgetRef ref,
    String password,
  ) async {
    final userId = userEntity?.uid;
    if (userId == null) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final dataRepository = ref.read(dataRepositoryProvider);
      await dataRepository.deleteAllUserData(userId);

      final authNotifier = ref.read(authNotifierProvider.notifier);
      await authNotifier.deleteAccount(password);

      if (context.mounted) {
        Navigator.pop(context);
        Navigator.pushReplacementNamed(context, AppRoutes.login);
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.accountDeletedSuccessfully)),
        );
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context);
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.errorDeletingAccount(e.toString()))),
        );
      }
    }
  }
}
