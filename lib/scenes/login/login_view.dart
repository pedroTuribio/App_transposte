import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../app/app_surface.dart';
import 'login_view_model.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key, required this.viewModel});
  final LoginViewModel viewModel;

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _nameController = TextEditingController();
  final _cpfController = TextEditingController();
  final _passwordController = TextEditingController();

  LoginViewModel get vm => widget.viewModel;

  @override
  void dispose() {
    _nameController.dispose();
    _cpfController.dispose();
    _passwordController.dispose();
    vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: _LoginBackdrop()),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(YellowSpacing.lg),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: ListenableBuilder(
                    listenable: vm,
                    builder: (context, _) => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: YellowColors.yellow500,
                                borderRadius: BorderRadius.circular(
                                  YellowSpacing.radiusMd,
                                ),
                                boxShadow: YellowShadows.md,
                              ),
                              child: const Icon(
                                Icons.directions_bus_rounded,
                                size: 27,
                                color: YellowColors.blue900,
                              ),
                            ),
                            const SizedBox(width: YellowSpacing.md),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'MEU TRANSPORTE',
                                  style: YellowTypography.bodyBold.copyWith(
                                    letterSpacing: 1.1,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  'Mobilidade urbana',
                                  style: YellowTypography.caption,
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: YellowSpacing.lg),
                        AppSurface(
                          padding: const EdgeInsets.all(YellowSpacing.lg),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                vm.isRegister
                                    ? 'CRIAR CONTA'
                                    : 'ACESSO À CONTA',
                                style: YellowTypography.caption.copyWith(
                                  color: YellowColors.orange600,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.1,
                                ),
                              ),
                              const SizedBox(height: YellowSpacing.xs),
                              Text(vm.title, style: YellowTypography.title1),
                              const SizedBox(height: YellowSpacing.xs),
                              Text(
                                vm.subtitle,
                                style: YellowTypography.body.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withValues(alpha: 0.68),
                                ),
                              ),
                              const SizedBox(height: YellowSpacing.lg),
                              if (vm.isRegister) ...[
                                YellowInput(
                                  label: 'Nome completo',
                                  hint: 'Seu nome',
                                  controller: _nameController,
                                  prefixIcon: Icons.badge_outlined,
                                  textInputAction: TextInputAction.next,
                                  errorText: vm.nameError,
                                  onChanged: vm.onNameChanged,
                                  enabled: !vm.isLoading,
                                ),
                                const SizedBox(height: YellowSpacing.sm),
                                DropdownButtonFormField<String>(
                                  initialValue: vm.cardType,
                                  decoration: const InputDecoration(
                                    labelText: 'Tipo de cartão',
                                    prefixIcon:
                                        Icon(Icons.credit_card_outlined),
                                  ),
                                  items: LoginViewModel.cardTypes
                                      .map(
                                        (type) => DropdownMenuItem<String>(
                                          value: type,
                                          child: Text(type),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: vm.isLoading
                                      ? null
                                      : vm.onCardTypeChanged,
                                ),
                                const SizedBox(height: YellowSpacing.xxs),
                                Text(
                                  _benefitHint(vm.cardType),
                                  style: YellowTypography.caption,
                                ),
                                const SizedBox(height: YellowSpacing.sm),
                              ],
                              YellowInput(
                                label: 'CPF',
                                hint: '000.000.000-00',
                                controller: _cpfController,
                                prefixIcon: Icons.person_outline_rounded,
                                keyboardType: TextInputType.number,
                                textInputAction: TextInputAction.next,
                                inputFormatters: const [CpfInputFormatter()],
                                errorText: vm.cpfError,
                                onChanged: vm.onCpfChanged,
                                enabled: !vm.isLoading,
                              ),
                              const SizedBox(height: YellowSpacing.sm),
                              YellowInput(
                                label: 'Senha',
                                hint: 'Mínimo de 6 caracteres',
                                controller: _passwordController,
                                obscureText: true,
                                prefixIcon: Icons.lock_outline_rounded,
                                textInputAction: TextInputAction.done,
                                errorText: vm.passwordError,
                                onChanged: vm.onPasswordChanged,
                                onSubmitted: (_) => vm.submit(),
                                enabled: !vm.isLoading,
                              ),
                              if (vm.formError != null) ...[
                                const SizedBox(height: YellowSpacing.sm),
                                Container(
                                  padding:
                                      const EdgeInsets.all(YellowSpacing.md),
                                  decoration: BoxDecoration(
                                    color: YellowColors.error
                                        .withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(
                                      YellowSpacing.radiusMd,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.error_outline,
                                        color: YellowColors.error,
                                      ),
                                      const SizedBox(width: YellowSpacing.sm),
                                      Expanded(
                                        child: Text(
                                          vm.formError!,
                                          style: YellowTypography.body.copyWith(
                                            color: YellowColors.error,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                              const SizedBox(height: YellowSpacing.lg),
                              YellowButton(
                                label: vm.submitLabel,
                                isLoading: vm.isLoading,
                                onPressed: vm.submit,
                              ),
                              const SizedBox(height: YellowSpacing.xs),
                              YellowButton(
                                label: vm.toggleLabel,
                                variant: YellowButtonVariant.ghost,
                                onPressed: vm.isLoading ? null : vm.toggleMode,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: YellowSpacing.md),
                        Text(
                          'Ambiente de demonstração · dados simulados',
                          textAlign: TextAlign.center,
                          style: YellowTypography.caption.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.48),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _benefitHint(String type) {
  switch (type) {
    case 'Comum':
      return 'Tarifa integral.';
    case 'Estudantil':
      return 'Meia tarifa para estudantes.';
    case 'Idoso':
      return 'Gratuidade para idosos (conforme regras locais).';
    case 'PCD':
      return 'Gratuidade para PCD (conforme regras locais).';
    default:
      return '';
  }
}

class _LoginBackdrop extends StatelessWidget {
  const _LoginBackdrop();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = Theme.of(context).scaffoldBackgroundColor;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            isDark ? YellowColors.darkSurface : YellowColors.yellow100,
            base,
          ],
          stops: const [0, 0.62],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -70,
            top: -80,
            child: Container(
              width: 230,
              height: 230,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: YellowColors.yellow500.withValues(alpha: 0.18),
              ),
            ),
          ),
          Positioned(
            left: -50,
            top: 120,
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: YellowColors.orange500.withValues(alpha: 0.08),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
