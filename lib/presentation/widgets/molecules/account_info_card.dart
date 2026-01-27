import 'package:flutter/material.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../../config/theme.dart';
import '../../../utils/formatters.dart';
import '../../../domain/entities/user_entity.dart';

class AccountInfoCard extends StatelessWidget {
  final UserEntity? userEntity;
  final VoidCallback? onSignOut;
  
  const AccountInfoCard({
    super.key,
    this.userEntity,
    this.onSignOut,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.email, color: AppTheme.primaryColor),
            title: Text(AppLocalizations.of(context)!.emailLabel),
            subtitle: Text(
              userEntity?.email ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: const Icon(Icons.chevron_right),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.calendar_today, color: AppTheme.primaryColor),
            title: Text(AppLocalizations.of(context)!.registrationDate),
            subtitle: Text(
              Formatters.formatDate(userEntity?.createdAt ?? DateTime.now()),
            ),
            trailing: const Icon(Icons.chevron_right),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.info_outline, color: AppTheme.primaryColor),
            title: Text(AppLocalizations.of(context)!.about),
            subtitle: Text(AppLocalizations.of(context)!.appVersion),
            trailing: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }
}
