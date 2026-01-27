import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../../../config/theme.dart';
import '../../../config/constants.dart';
import '../../../config/routes.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../../utils/validators.dart';
import '../atoms/primary_button.dart';
import '../molecules/form_field.dart';

class RegisterScaffold extends ConsumerStatefulWidget {
  const RegisterScaffold({super.key});

  @override
  ConsumerState<RegisterScaffold> createState() => _RegisterScaffoldState();
}

class _RegisterScaffoldState extends ConsumerState<RegisterScaffold> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.paddingL),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  AppLocalizations.of(context)!.createAccount,
                  style: Theme.of(context).textTheme.displayLarge,
                ),

                const SizedBox(height: AppConstants.paddingXS),

                Text(
                  AppLocalizations.of(context)!.beginYourJourney,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),

                const SizedBox(height: AppConstants.paddingXL),

                FormFieldMolecule(
                  controller: _nameController,
                  label: AppLocalizations.of(context)!.fullName,
                  icon: Icons.person_outline,
                  validator: (value) => Validators.validateName(value, context),
                ),

                const SizedBox(height: AppConstants.paddingM),

                FormFieldMolecule(
                  controller: _emailController,
                  label: AppLocalizations.of(context)!.email,
                  hint: AppLocalizations.of(context)!.emailHint,
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) => Validators.validateEmail(value, context),
                ),

                const SizedBox(height: AppConstants.paddingM),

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

                const SizedBox(height: AppConstants.paddingM),

                FormFieldMolecule(
                  controller: _confirmPasswordController,
                  label: AppLocalizations.of(context)!.confirmPassword,
                  icon: Icons.lock_outline,
                  obscureText: _obscureConfirmPassword,
                  validator: (value) => Validators.validateConfirmPassword(value, _passwordController.text, context),
                  suffix: IconButton(
                    icon: Icon(
                      _obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
                      color: AppTheme.textSecondary,
                    ),
                    onPressed: () {
                      setState(() => _obscureConfirmPassword = !_obscureConfirmPassword);
                    },
                  ),
                ),

                const SizedBox(height: AppConstants.paddingXL),

                Consumer(
                  builder: (context, ref, _) {
                    final authState = ref.watch(authNotifierProvider);
                    return authState.when(
                      data: (state) => PrimaryButton(
                        text: AppLocalizations.of(context)!.register,
                        onPressed: () => _handleRegister(),
                        isLoading: state.isLoading,
                      ),
                      loading: () => PrimaryButton(
                        text: AppLocalizations.of(context)!.register,
                        onPressed: () {},
                        isLoading: true,
                      ),
                      error: (_, __) => PrimaryButton(
                        text: AppLocalizations.of(context)!.register,
                        onPressed: () => _handleRegister(),
                      ),
                    );
                  },
                ),

                const SizedBox(height: AppConstants.paddingM),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(AppLocalizations.of(context)!.alreadyHaveAccount),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(AppLocalizations.of(context)!.signIn),
                    ),
                  ],
                ),

                Consumer(
                  builder: (context, ref, _) {
                    final authState = ref.watch(authNotifierProvider);
                    return authState.when(
                      data: (state) {
                        if (state.errorMessage != null) {
                          return Padding(
                            padding: const EdgeInsets.only(top: AppConstants.paddingM),
                            child: Container(
                              padding: const EdgeInsets.all(AppConstants.paddingM),
                              decoration: BoxDecoration(
                                color: Colors.red.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(AppConstants.radiusM),
                              ),
                              child: Text(
                                state.errorMessage!,
                                style: const TextStyle(color: Colors.red),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                      loading: () => const SizedBox.shrink(),
                      error: (error, stack) => Padding(
                        padding: const EdgeInsets.only(top: AppConstants.paddingM),
                        child: Container(
                          padding: const EdgeInsets.all(AppConstants.paddingM),
                          decoration: BoxDecoration(
                            color: Colors.red.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(AppConstants.radiusM),
                          ),
                          child: Text(
                            error.toString(),
                            style: const TextStyle(color: Colors.red),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleRegister() async {
    if (_formKey.currentState!.validate()) {
      final authNotifier = ref.read(authNotifierProvider.notifier);
      final success = await authNotifier.register(
        _emailController.text.trim(),
        _passwordController.text,
        _nameController.text.trim(),
      );

      if (success && mounted) {
        Navigator.pushReplacementNamed(context, AppRoutes.home);
      }
    }
  }
}
