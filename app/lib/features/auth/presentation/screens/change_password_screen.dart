import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:konjo_shorts/core/theme/app_theme.dart';
import 'package:konjo_shorts/generated/l10n/app_localizations.dart';

import '../bloc/profile_cubit.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (_newPasswordController.text != _confirmPasswordController.text) {
      _showMessage(l10n.profilePasswordMismatch, false);
      return;
    }
    final error = await context.read<ProfileCubit>().changePassword(
          currentPassword: _currentPasswordController.text,
          newPassword: _newPasswordController.text,
        );
    if (!mounted) {
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    if (error == null) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.profilePasswordChanged),
          backgroundColor: AppColors.primary,
        ),
      );
      context.pop();
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: AppColors.red,
        ),
      );
    }
  }

  void _showMessage(String message, bool isSuccess) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isSuccess ? AppColors.primary : AppColors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileChangePasswordTitle)),
      body: BlocBuilder<ProfileCubit, ProfileState>(
        builder: (context, profileState) {
          final busy = profileState is ProfileBusy &&
              profileState.action == ProfileAction.changePassword;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                l10n.profileChangePasswordHint,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      key: const ValueKey('change_password_current_field'),
                      controller: _currentPasswordController,
                      decoration: InputDecoration(
                        labelText: l10n.profileCurrentPassword,
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                      ),
                      obscureText: true,
                      enabled: !busy,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return l10n.passwordRequired;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      key: const ValueKey('change_password_new_field'),
                      controller: _newPasswordController,
                      decoration: InputDecoration(
                        labelText: l10n.profileNewPassword,
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.lock_reset_rounded),
                      ),
                      obscureText: true,
                      enabled: !busy,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return l10n.passwordRequired;
                        }
                        if (value.length < 8) {
                          return l10n.errorWeakPassword;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      key: const ValueKey('change_password_confirm_field'),
                      controller: _confirmPasswordController,
                      decoration: InputDecoration(
                        labelText: l10n.profileConfirmPassword,
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.lock_rounded),
                      ),
                      obscureText: true,
                      enabled: !busy,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return l10n.passwordRequired;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      key: const ValueKey('change_password_submit_button'),
                      onPressed: busy ? null : _submit,
                      icon: busy
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.password_rounded),
                      label: Text(l10n.profileChangePasswordButton),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
