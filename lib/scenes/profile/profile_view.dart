import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../app/app_navigator.dart';
import 'profile_view_model.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key, required this.viewModel});
  final ProfileViewModel viewModel;

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  ProfileViewModel get vm => widget.viewModel;

  @override
  void initState() {
    super.initState();
    vm.load();
  }

  @override
  void dispose() {
    vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Perfil e Cartão')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: vm,
          builder: (context, _) => switch (vm.status) {
            ProfileStatus.loading =>
              const Center(child: CircularProgressIndicator()),
            ProfileStatus.error => Center(
                child: Padding(
                  padding: const EdgeInsets.all(YellowSpacing.lg),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(vm.errorMessage ?? 'Erro ao carregar.',
                          textAlign: TextAlign.center),
                      const SizedBox(height: YellowSpacing.md),
                      YellowButton(
                        label: 'Tentar novamente',
                        expanded: false,
                        onPressed: vm.load,
                      ),
                    ],
                  ),
                ),
              ),
            ProfileStatus.ready => _buildContent(context),
          },
        ),
      ),
      bottomNavigationBar: YellowNavigationBar(
        items: appNavItems,
        currentIndex: 1,
        onTap: vm.onTabSelected,
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surface;
    return ListView(
      padding: const EdgeInsets.all(YellowSpacing.lg),
      children: [
        Center(
          child: CircleAvatar(
            radius: 44,
            backgroundColor: YellowColors.yellow500,
            child: Text(vm.initials,
                style: YellowTypography.title1
                    .copyWith(color: YellowColors.blue900)),
          ),
        ),
        const SizedBox(height: YellowSpacing.md),
        Center(child: Text(vm.name, style: YellowTypography.title2)),
        const SizedBox(height: YellowSpacing.xs),
        const Center(child: CategoryBadge(label: 'Aluno · Estudantil')),
        const SizedBox(height: YellowSpacing.lg),
        Container(
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(YellowSpacing.radiusLg),
            boxShadow: YellowShadows.sm,
          ),
          child: Column(
            children: [
              _InfoTile(icon: Icons.badge_outlined, label: 'Nome', value: vm.name),
              const Divider(height: 1),
              _InfoTile(
                  icon: Icons.pin_outlined, label: 'CPF', value: vm.maskedCpf),
              const Divider(height: 1),
              _InfoTile(
                  icon: Icons.school_outlined,
                  label: 'Matrícula',
                  value: vm.registration),
              if (vm.email.isNotEmpty) ...[
                const Divider(height: 1),
                _InfoTile(
                    icon: Icons.mail_outline, label: 'E-mail', value: vm.email),
              ],
            ],
          ),
        ),
        const SizedBox(height: YellowSpacing.md),
        Container(
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(YellowSpacing.radiusLg),
            boxShadow: YellowShadows.sm,
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(YellowSpacing.radiusLg),
            child: SwitchListTile(
              secondary: Icon(vm.isDark
                  ? Icons.dark_mode_rounded
                  : Icons.light_mode_rounded),
              title: const Text('Tema escuro'),
              subtitle: Text(vm.isDark ? 'Escuro' : 'Claro'),
              value: vm.isDark,
              onChanged: vm.toggleTheme,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(YellowSpacing.radiusLg)),
            ),
          ),
        ),
        const SizedBox(height: YellowSpacing.md),
        Container(
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(YellowSpacing.radiusLg),
            boxShadow: YellowShadows.sm,
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(YellowSpacing.radiusLg),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: YellowColors.yellow100,
                child: const Icon(Icons.lock_outline_rounded,
                    color: YellowColors.orange600),
              ),
              title: const Text('Criar nova senha',
                  style: YellowTypography.bodyBold),
              subtitle: const Text('Atualize o acesso da sua conta'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _showNewPasswordSheet(context),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(YellowSpacing.radiusLg)),
            ),
          ),
        ),
        const SizedBox(height: YellowSpacing.md),
        Container(
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(YellowSpacing.radiusLg),
            boxShadow: YellowShadows.sm,
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(YellowSpacing.radiusLg),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: YellowColors.yellow100,
                child: const Icon(Icons.help_outline_rounded,
                    color: YellowColors.orange600),
              ),
              title: const Text('Ajuda e suporte',
                  style: YellowTypography.bodyBold),
              subtitle: const Text('FAQ e chamados simulados'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: vm.openSupport,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(YellowSpacing.radiusLg)),
            ),
          ),
        ),
        const SizedBox(height: YellowSpacing.xl),
        YellowButton(
          label: 'Sair da Conta',
          icon: Icons.logout_rounded,
          variant: YellowButtonVariant.outline,
          isLoading: vm.isLoggingOut,
          onPressed: vm.logout,
        ),
      ],
    );
  }

  Future<void> _showNewPasswordSheet(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(YellowSpacing.radiusLg)),
      ),
      builder: (_) => _NewPasswordSheet(
        viewModel: vm,
        onSaved: () => messenger.showSnackBar(
          const SnackBar(content: Text('Senha atualizada com sucesso.')),
        ),
      ),
    );
  }
}

class _NewPasswordSheet extends StatefulWidget {
  const _NewPasswordSheet({
    required this.viewModel,
    required this.onSaved,
  });

  final ProfileViewModel viewModel;
  final VoidCallback onSaved;

  @override
  State<_NewPasswordSheet> createState() => _NewPasswordSheetState();
}

class _NewPasswordSheetState extends State<_NewPasswordSheet> {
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
    final confirmError = widget.viewModel.validateConfirmation(
        _confirmationController.text, password);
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
                  setState(() =>
                      _newPasswordError = vm.validateNewPassword(value));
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

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label, style: YellowTypography.caption),
      subtitle: Text(value, style: YellowTypography.bodyLarge),
    );
  }
}
