import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../config/routes.dart';
import '../../../config/theme.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../../utils/validators.dart';
import '../../../utils/responsive.dart';
import '../../providers/auth_provider.dart';
import '../atoms/primary_button.dart';
import '../molecules/form_field.dart';
import '../molecules/error_message.dart';

class LoginForm extends ConsumerStatefulWidget {
  const LoginForm({super.key});

  @override
  ConsumerState<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends ConsumerState<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      final authNotifier = ref.read(authNotifierProvider.notifier);
      final success = await authNotifier.signIn(
        _emailController.text.trim(),
        _passwordController.text,
      );
      
      if (success && mounted) {
        Navigator.pushReplacementNamed(context, AppRoutes.home);
      }
    }
  }

  void _showForgotPasswordDialog() {
    final emailController = TextEditingController();
    
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.resetPassword),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.resetPasswordMessage),
            const SizedBox(height: 16),
            FormFieldMolecule(
              controller: emailController,
              label: l10n.email,
              keyboardType: TextInputType.emailAddress,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () async {
              final authNotifier = ref.read(authNotifierProvider.notifier);
              await authNotifier.resetPassword(emailController.text.trim());
              if (mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.testNotificationSent)),
                );
              }
            },
            child: Text(l10n.send),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final padding = context.getResponsivePadding();
    
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: context.isMobile ? padding * 2 : padding * 3),
          
          FormFieldMolecule(
            controller: _emailController,
            label: AppLocalizations.of(context)!.email,
            hint: AppLocalizations.of(context)!.emailHint,
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: (value) => Validators.validateEmail(value, context),
          ),
          
          SizedBox(height: padding),
          
          FormFieldMolecule(
            controller: _passwordController,
            label: AppLocalizations.of(context)!.password,
            icon: Icons.lock_outline,
            obscureText: _obscurePassword,
            validator: (value) => Validators.validatePassword(value, context),
            suffix: IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility_off : Icons.visibility,
                color: AppTheme.textSecondary,
              ),
              onPressed: () {
                setState(() => _obscurePassword = !_obscurePassword);
              },
            ),
          ),
          
          SizedBox(height: padding),
          
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _showForgotPasswordDialog,
              child: Text(
                AppLocalizations.of(context)!.forgotPassword,
                style: TextStyle(
                  fontSize: context.getResponsiveFontSize(
                    mobile: 14,
                    tablet: 15,
                    desktop: 16,
                  ),
                ),
              ),
            ),
          ),
          
          SizedBox(height: padding * 1.5),
          
          authState.when(
            data: (state) => PrimaryButton(
              text: AppLocalizations.of(context)!.signIn,
              onPressed: () => _handleLogin(),
              isLoading: state.isLoading,
            ),
            loading: () => PrimaryButton(
              text: AppLocalizations.of(context)!.signIn,
              onPressed: null,
              isLoading: true,
            ),
            error: (_, __) => PrimaryButton(
              text: AppLocalizations.of(context)!.signIn,
              onPressed: () => _handleLogin(),
            ),
          ),
          
          SizedBox(height: padding),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                AppLocalizations.of(context)!.dontHaveAccount,
                style: TextStyle(
                  fontSize: context.getResponsiveFontSize(
                    mobile: 14,
                    tablet: 15,
                    desktop: 16,
                  ),
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pushNamed(context, AppRoutes.register);
                },
                child: Text(
                  AppLocalizations.of(context)!.signUp,
                  style: TextStyle(
                    fontSize: context.getResponsiveFontSize(
                      mobile: 14,
                      tablet: 15,
                      desktop: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
          
          authState.when(
            data: (state) {
              if (state.errorMessage != null) {
                return ErrorMessage(message: state.errorMessage!);
              }
              return const SizedBox.shrink();
            },
            loading: () => const SizedBox.shrink(),
            error: (error, stack) => ErrorMessage(message: error.toString()),
          ),
        ],
      ),
    );
  }
}
