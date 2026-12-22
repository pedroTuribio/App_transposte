import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../app/app_navigation_bar.dart';
import '../../app/app_navigator.dart';
import '../../app/app_surface.dart';
import 'profile_view_model.dart';
import 'widgets/new_password_sheet.dart';
import 'widgets/profile_cards.dart';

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
        ProfileHero(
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
              ProfileInfoTile(
                icon: Icons.badge_outlined,
                label: 'Nome',
                value: vm.name,
              ),
              const Divider(height: 1),
              ProfileInfoTile(
                icon: Icons.pin_outlined,
                label: 'CPF',
                value: vm.maskedCpf,
              ),
              const Divider(height: 1),
              ProfileInfoTile(
                icon: Icons.school_outlined,
                label: 'Matrícula',
                value: vm.registration,
              ),
              const Divider(height: 1),
              ProfileInfoTile(
                icon: Icons.credit_card_outlined,
                label: 'Tipo de cartão',
                value: vm.cardType,
              ),
              const Divider(height: 1),
              ProfileInfoTile(
                icon: Icons.local_offer_outlined,
                label: 'Benefício',
                value: vm.benefitLabel,
              ),
              if (vm.email.isNotEmpty) ...[
                const Divider(height: 1),
                ProfileInfoTile(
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
              ProfileActionTile(
                icon: Icons.lock_outline_rounded,
                title: 'Criar nova senha',
                subtitle: 'Atualize o acesso da sua conta',
                onTap: () => _showNewPasswordSheet(context),
              ),
              const Divider(height: 1),
              ProfileActionTile(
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
      builder: (_) => NewPasswordSheet(
        viewModel: vm,
        onSaved: () => messenger.showSnackBar(
          const SnackBar(content: Text('Senha atualizada com sucesso.')),
        ),
      ),
    );
  }
}
