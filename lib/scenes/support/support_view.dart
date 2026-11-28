import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'support_view_model.dart';

class SupportView extends StatefulWidget {
  const SupportView({super.key, required this.viewModel});
  final SupportViewModel viewModel;

  @override
  State<SupportView> createState() => _SupportViewState();
}

class _SupportViewState extends State<SupportView> {
  final _messageController = TextEditingController();

  SupportViewModel get vm => widget.viewModel;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ajuda e suporte'),
        leading: IconButton(
          tooltip: 'Voltar',
          onPressed: vm.goBack,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: vm,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.all(YellowSpacing.lg),
            children: [
              Container(
                padding: const EdgeInsets.all(YellowSpacing.md),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(YellowSpacing.radiusLg),
                  boxShadow: YellowShadows.sm,
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: YellowColors.yellow500,
                      child: const Icon(Icons.support_agent_rounded,
                          color: YellowColors.blue900),
                    ),
                    const SizedBox(width: YellowSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Precisa de ajuda?',
                              style: YellowTypography.title3),
                          const SizedBox(height: YellowSpacing.xxs),
                          Text(
                            'Escolha o assunto e descreva o que aconteceu.',
                            style: YellowTypography.caption,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: YellowSpacing.lg),
              const Text('Assunto', style: YellowTypography.bodyBold),
              const SizedBox(height: YellowSpacing.sm),
              Wrap(
                spacing: YellowSpacing.sm,
                runSpacing: YellowSpacing.sm,
                children: [
                  for (final subject in SupportViewModel.subjects)
                    ChoiceChip(
                      label: Text(subject),
                      selected: vm.subject == subject,
                      onSelected: vm.isSubmitting
                          ? null
                          : (_) => vm.selectSubject(subject),
                    ),
                ],
              ),
              const SizedBox(height: YellowSpacing.md),
              YellowInput(
                label: 'Descreva o problema',
                hint: 'Ex: fiz uma recarga e o saldo não atualizou',
                controller: _messageController,
                prefixIcon: Icons.chat_bubble_outline_rounded,
                errorText: vm.error,
                enabled: !vm.isSubmitting,
                onChanged: vm.onMessageChanged,
              ),
              const SizedBox(height: YellowSpacing.md),
              YellowButton(
                label: 'Abrir chamado',
                icon: Icons.send_rounded,
                isLoading: vm.isSubmitting,
                onPressed: () =>
                    vm.submit(message: _messageController.text),
              ),
              if (vm.protocol != null) ...[
                const SizedBox(height: YellowSpacing.md),
                Container(
                  padding: const EdgeInsets.all(YellowSpacing.md),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius:
                        BorderRadius.circular(YellowSpacing.radiusLg),
                    boxShadow: YellowShadows.xs,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CategoryBadge(
                        label: 'Chamado aberto',
                        tone: BadgeTone.success,
                        icon: Icons.check_circle_rounded,
                      ),
                      const SizedBox(height: YellowSpacing.sm),
                      Text(
                        'Protocolo: ${vm.protocol}',
                        style: YellowTypography.bodyBold,
                      ),
                      const SizedBox(height: YellowSpacing.sm),
                      YellowButton(
                        label: 'Conversar com atendente',
                        icon: Icons.chat_rounded,
                        onPressed: vm.openChat,
                      ),
                      const SizedBox(height: YellowSpacing.sm),
                      YellowButton(
                        label: 'Copiar protocolo',
                        icon: Icons.copy_rounded,
                        variant: YellowButtonVariant.outline,
                        expanded: false,
                        onPressed: () async {
                          await Clipboard.setData(
                            ClipboardData(text: vm.protocol ?? ''),
                          );
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Protocolo copiado.')),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: YellowSpacing.xl),
              const Text('Perguntas frequentes',
                  style: YellowTypography.title3),
              const SizedBox(height: YellowSpacing.sm),
              for (final item in vm.faq)
                Container(
                  margin: const EdgeInsets.only(bottom: YellowSpacing.sm),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius:
                        BorderRadius.circular(YellowSpacing.radiusLg),
                    boxShadow: YellowShadows.xs,
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: ExpansionTile(
                      title: Text(item.question,
                          style: YellowTypography.bodyBold),
                      iconColor: YellowColors.orange600,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            YellowSpacing.md,
                            0,
                            YellowSpacing.md,
                            YellowSpacing.md,
                          ),
                          child:
                              Text(item.answer, style: YellowTypography.body),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: YellowSpacing.md),
              const Center(
                child: Text(
                  'Atendimento simulado para demonstração.',
                  style: YellowTypography.caption,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
