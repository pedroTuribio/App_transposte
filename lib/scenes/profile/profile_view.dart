import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../app/app_navigation_bar.dart';
import '../../app/app_navigator.dart';
import '../../app/app_surface.dart';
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
      bottomNavigationBar: AppNavigationBar(
        items: appNavItems,
        currentIndex: 1,
        onTap: vm.onTabSelected,
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        YellowSpacing.lg,
        YellowSpacing.md,
        YellowSpacing.lg,
        YellowSpacing.xl,
      ),
      children: [
        _ProfileHero(
          name: vm.name,
          initials: vm.initials,
          cpf: vm.maskedCpf,
          cardType: vm.cardType,
        ),
        const SizedBox(height: YellowSpacing.lg),
        const AppSectionHeader(
          title: 'Dados do titular',
          subtitle: 'Informações vinculadas ao cartão',
        ),
        const SizedBox(height: YellowSpacing.sm),
        AppSurface(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _InfoTile(
                icon: Icons.badge_outlined,
                label: 'Nome',
                value: vm.name,
              ),
              const Divider(height: 1),
              _InfoTile(
                icon: Icons.pin_outlined,
                label: 'CPF',
                value: vm.maskedCpf,
              ),
              const Divider(height: 1),
              _InfoTile(
                icon: Icons.school_outlined,
                label: 'Matrícula',
                value: vm.registration,
              ),
              const Divider(height: 1),
              _InfoTile(
                icon: Icons.credit_card_outlined,
                label: 'Tipo de cartão',
                value: vm.cardType,
              ),
              const Divider(height: 1),
              _InfoTile(
                icon: Icons.local_offer_outlined,
                label: 'Benefício',
                value: vm.benefitLabel,
              ),
              if (vm.email.isNotEmpty) ...[
                const Divider(height: 1),
                _InfoTile(
                  icon: Icons.mail_outline_rounded,
                  label: 'E-mail',
                  value: vm.email,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: YellowSpacing.lg),
        const AppSectionHeader(
          title: 'Preferências',
          subtitle: 'Aparência e acessibilidade',
        ),
        const SizedBox(height: YellowSpacing.sm),
        AppSurface(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              SwitchListTile(
                secondary: AppIconTile(
                  icon: vm.isDark
                      ? Icons.dark_mode_rounded
                      : Icons.light_mode_rounded,
                  size: 38,
                ),
                title: const Text('Tema escuro'),
                subtitle: Text(vm.isDark ? 'Escuro' : 'Claro'),
                value: vm.isDark,
                onChanged: vm.toggleTheme,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(
                    Radius.circular(YellowSpacing.radiusXl),
                  ),
                ),
              ),
              const Divider(height: 1),
              SwitchListTile(
                secondary: const AppIconTile(
                  icon: Icons.text_fields_rounded,
                  size: 38,
                ),
                title: const Text('Fonte ampliada'),
                subtitle: const Text('Aumenta o tamanho dos textos'),
                value: vm.isLargeText,
                onChanged: vm.toggleLargeText,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(
                    Radius.circular(YellowSpacing.radiusXl),
                  ),
                ),
              ),
              const Divider(height: 1),
              SwitchListTile(
                secondary: const AppIconTile(
                  icon: Icons.contrast_rounded,
                  size: 38,
                ),
                title: const Text('Alto contraste'),
                subtitle:
                    const Text('Reforça cores e bordas para melhor leitura'),
                value: vm.isHighContrast,
                onChanged: vm.toggleHighContrast,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(
                    Radius.circular(YellowSpacing.radiusXl),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: YellowSpacing.lg),
        const AppSectionHeader(
          title: 'Conta e suporte',
          subtitle: 'Segurança e atendimento',
        ),
        const SizedBox(height: YellowSpacing.sm),
        AppSurface(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _ProfileActionTile(
                icon: Icons.lock_outline_rounded,
                title: 'Criar nova senha',
                subtitle: 'Atualize o acesso da sua conta',
                onTap: () => _showNewPasswordSheet(context),
              ),
              const Divider(height: 1),
              _ProfileActionTile(
                icon: Icons.help_outline_rounded,
                title: 'Ajuda e suporte',
                subtitle: 'FAQ e chamados simulados',
                onTap: vm.openSupport,
              ),
            ],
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
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(YellowSpacing.radiusLg)),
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

class _ProfileHero extends StatelessWidget {
  const _ProfileHero({
    required this.name,
    required this.initials,
    required this.cpf,
    required this.cardType,
  });

  final String name;
  final String initials;
  final String cpf;
  final String cardType;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [YellowColors.blue900, YellowColors.blue700],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(YellowSpacing.radiusXl),
        boxShadow: YellowShadows.lg,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(YellowSpacing.radiusXl),
        child: Stack(
          children: [
            Positioned(
              right: -36,
              top: -46,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: YellowColors.yellow500.withValues(alpha: 0.16),
                ),
              ),
            ),
            Positioned(
              right: 28,
              bottom: -30,
              child: Container(
                width: 92,
                height: 92,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: YellowColors.orange500.withValues(alpha: 0.12),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(YellowSpacing.lg),
              child: Row(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: YellowColors.yellow500,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: YellowColors.neutral0.withValues(alpha: 0.18),
                        width: 3,
                      ),
                    ),
                    child: Text(
                      initials,
                      style: YellowTypography.title2.copyWith(
                        color: YellowColors.blue900,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: YellowSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: YellowTypography.title2.copyWith(
                            color: YellowColors.neutral0,
                          ),
                        ),
                        const SizedBox(height: YellowSpacing.xs),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: YellowSpacing.sm,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color:
                                YellowColors.yellow500.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(
                              YellowSpacing.radiusPill,
                            ),
                            border: Border.all(
                              color: YellowColors.yellow500
                                  .withValues(alpha: 0.36),
                            ),
                          ),
                          child: Text(
                            'Cartão $cardType',
                            style: YellowTypography.caption.copyWith(
                              color: YellowColors.yellow500,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: YellowSpacing.sm),
                        Text(
                          cpf,
                          style: YellowTypography.caption.copyWith(
                            color:
                                YellowColors.neutral0.withValues(alpha: 0.62),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile(
      {required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: YellowSpacing.md,
        vertical: YellowSpacing.sm + YellowSpacing.xs,
      ),
      child: Row(
        children: [
          AppIconTile(icon: icon, size: 38),
          const SizedBox(width: YellowSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: YellowTypography.caption),
                const SizedBox(height: 1),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: YellowTypography.bodyBold,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileActionTile extends StatelessWidget {
  const _ProfileActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: AppIconTile(icon: icon, size: 38),
      title: Text(title, style: YellowTypography.bodyBold),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(
          Radius.circular(YellowSpacing.radiusXl),
        ),
      ),
    );
  }
}
