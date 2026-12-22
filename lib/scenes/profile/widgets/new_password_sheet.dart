import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../profile_view_model.dart';

class NewPasswordSheet extends StatefulWidget {
  const NewPasswordSheet({
    super.key,
    required this.viewModel,
    required this.onSaved,
  });

  final ProfileViewModel viewModel;
  final VoidCallback onSaved;

  @override
  State<NewPasswordSheet> createState() => NewPasswordSheetState();
}

class NewPasswordSheetState extends State<NewPasswordSheet> {
  final _newPasswordController = TextEditingController();
  final _confirmationController = TextEditingController();
  String? _newPasswordError;
  String? _confirmationError;

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final password = _newPasswordController.text;
    final passwordError = widget.viewModel.validateNewPassword(password);
    final confirmError = widget.viewModel
        .validateConfirmation(_confirmationController.text, password);
    setState(() {
      _newPasswordError = passwordError;
      _confirmationError = confirmError;
    });
    if (passwordError != null || confirmError != null) return;

    final saved = await widget.viewModel.saveNewPassword(password: password);
    if (!saved || !mounted) return;
    widget.onSaved();
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) => SingleChildScrollView(
        padding: EdgeInsets.only(
          left: YellowSpacing.lg,
          right: YellowSpacing.lg,
          top: YellowSpacing.lg,
          bottom: MediaQuery.of(context).viewInsets.bottom + YellowSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: YellowColors.yellow500,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: YellowSpacing.md),
            Text('Criar nova senha', style: YellowTypography.title3),
            const SizedBox(height: YellowSpacing.xs),
            const Text('Escolha uma senha com pelo menos 6 caracteres.',
                style: YellowTypography.bodyLarge),
            const SizedBox(height: YellowSpacing.lg),
            YellowInput(
              label: 'Nova senha',
              hint: 'Mínimo de 6 caracteres',
              controller: _newPasswordController,
              obscureText: true,
              prefixIcon: Icons.lock_outline_rounded,
              textInputAction: TextInputAction.next,
              errorText: _newPasswordError,
              enabled: !vm.isSavingPassword,
              onChanged: (value) {
                vm.clearPasswordFormError();
                if (_newPasswordError != null) {
                  setState(
                      () => _newPasswordError = vm.validateNewPassword(value));
                }
              },
            ),
            YellowInput(
              label: 'Confirmar nova senha',
              hint: 'Repita a senha',
              controller: _confirmationController,
              obscureText: true,
              prefixIcon: Icons.lock_reset_rounded,
              textInputAction: TextInputAction.done,
              errorText: _confirmationError,
              enabled: !vm.isSavingPassword,
              onChanged: (value) {
                if (_confirmationError != null) {
                  setState(() => _confirmationError = vm.validateConfirmation(
                      value, _newPasswordController.text));
                }
              },
              onSubmitted: (_) => _submit(),
            ),
            if (vm.passwordFormError != null) ...[
              const SizedBox(height: YellowSpacing.sm),
              Container(
                padding: const EdgeInsets.all(YellowSpacing.md),
                decoration: BoxDecoration(
                  color: YellowColors.error.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(YellowSpacing.radiusMd),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, color: YellowColors.error),
                    const SizedBox(width: YellowSpacing.sm),
                    Expanded(
                      child: Text(vm.passwordFormError!,
                          style: YellowTypography.body
                              .copyWith(color: YellowColors.error)),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: YellowSpacing.lg),
            YellowButton(
              label: 'Salvar nova senha',
              isLoading: vm.isSavingPassword,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
