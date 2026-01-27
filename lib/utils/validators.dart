import 'package:flutter/material.dart';
import 'package:wellness_app/l10n/app_localizations.dart';

class Validators {
  static String? validateEmail(String? value, BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (value == null || value.isEmpty) {
      return l10n.pleaseEnterEmail;
    }

    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return l10n.pleaseEnterValidEmail;
    }

    return null;
  }

  static String? validatePassword(String? value, BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (value == null || value.isEmpty) {
      return l10n.pleaseEnterPassword;
    }

    if (value.length < 8) {
      return l10n.passwordMinLength;
    }

    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return l10n.passwordMustContainUppercase;
    }

    if (!RegExp(r'[a-z]').hasMatch(value)) {
      return l10n.passwordMustContainLowercase;
    }

    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return l10n.passwordMustContainNumber;
    }

    return null;
  }

  static String? validateName(String? value, BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (value == null || value.isEmpty) {
      return l10n.pleaseEnterName;
    }

    if (value.length < 2) {
      return l10n.nameMinLength;
    }

    if (value.length > 50) {
      return l10n.nameMaxLength;
    }

    if (!RegExp(r'^[a-zA-ZáéíóúÁÉÍÓÚñÑüÜ\s]+$').hasMatch(value)) {
      return l10n.nameOnlyLetters;
    }

    return null;
  }

  static String? validatePhone(String? value, BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (value == null || value.isEmpty) {
      return l10n.pleaseEnterPhone;
    }

    final phoneRegex = RegExp(r'^\+?[0-9]{10,15}$');
    if (!phoneRegex.hasMatch(value.replaceAll(RegExp(r'[\s\-\(\)]'), ''))) {
      return l10n.pleaseEnterValidPhone;
    }

    return null;
  }

  static String? validateConfirmPassword(String? value, String password, BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (value == null || value.isEmpty) {
      return l10n.pleaseConfirmPassword;
    }

    if (value != password) {
      return l10n.passwordsDoNotMatch;
    }

    return null;
  }

  static String? validateRequired(String? value, String fieldName, BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (value == null || value.isEmpty) {
      return l10n.pleaseEnter(fieldName);
    }
    return null;
  }

  static String? validateMinLength(String? value, int minLength, String fieldName, BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (value == null || value.isEmpty) {
      return l10n.pleaseEnter(fieldName);
    }

    if (value.length < minLength) {
      return l10n.mustBeAtLeast(fieldName, minLength);
    }

    return null;
  }

  static String? validateMaxLength(String? value, int maxLength, String fieldName, BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (value != null && value.length > maxLength) {
      return l10n.cannotExceed(fieldName, maxLength);
    }

    return null;
  }

  static String? validateAmount(String? value, BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (value == null || value.isEmpty) {
      return l10n.pleaseEnter(l10n.amount);
    }

    final amount = double.tryParse(value);
    if (amount == null) {
      return l10n.pleaseEnterValidAmount;
    }

    if (amount <= 0) {
      return l10n.amountMustBePositive;
    }

    if (amount > 1000000) {
      return l10n.amountTooLarge;
    }

    return null;
  }
}
