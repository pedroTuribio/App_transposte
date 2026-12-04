import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'support_view_model.dart';
import 'ticket.dart';

class SupportView extends StatefulWidget {
  const SupportView({super.key, required this.viewModel});
  final SupportViewModel viewModel;

  @override
  State<SupportView> createState() => _SupportViewState();
}

class _SupportViewState extends State<SupportView> {
  late final TextEditingController _messageController;

  SupportViewModel get vm => widget.viewModel;

  @override
  void initState() {
    super.initState();
    _messageController = TextEditingController(text: vm.initialMessage);
    vm.loadTickets();
  }

  @override
  void dispose() {
    _messageController.dispose();
    vm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    await vm.submit(message: _messageController.text);
    if (vm.lastTicket != null) _messageController.clear();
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
              if (vm.transactionId != null) ...[
                const SizedBox(height: YellowSpacing.md),
                CategoryBadge(
                  label: 'Chamado sobre a recarga #${vm.transactionId}',
                  tone: BadgeTone.info,
                  icon: Icons.link_rounded,
                ),
              ],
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
                onPressed: _submit,
              ),
              if (vm.lastTicket != null) ...[
                const SizedBox(height: YellowSpacing.md),
                Container(
                  padding: const EdgeInsets.all(YellowSpacing.md),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(YellowSpacing.radiusLg),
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
                        'Protocolo: ${vm.lastTicket!.protocol}',
                        style: YellowTypography.bodyBold,
                      ),
                      const SizedBox(height: YellowSpacing.sm),
                      YellowButton(
                        label: 'Conversar com atendente',
                        icon: Icons.chat_rounded,
                        onPressed: () => vm.openChat(vm.lastTicket!),
                      ),
                      const SizedBox(height: YellowSpacing.sm),
                      YellowButton(
                        label: 'Copiar protocolo',
                        icon: Icons.copy_rounded,
                        variant: YellowButtonVariant.outline,
                        expanded: false,
                        onPressed: () async {
                          await Clipboard.setData(
                            ClipboardData(text: vm.lastTicket!.protocol),
                          );
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Protocolo copiado.')),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: YellowSpacing.xl),
              Row(
                children: [
                  const Expanded(
                    child:
                        Text('Meus chamados', style: YellowTypography.title3),
                  ),
                  if (vm.tickets.isNotEmpty)
                    CategoryBadge(
                      label: '${vm.tickets.length}',
                      tone: BadgeTone.neutral,
                    ),
                ],
              ),
              const SizedBox(height: YellowSpacing.sm),
              if (vm.isLoadingTickets)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: YellowSpacing.md),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (vm.tickets.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: YellowSpacing.sm),
                  child: Text(
                    'Você ainda não abriu nenhum chamado.',
                    style: YellowTypography.caption,
                  ),
                )
              else
                for (final ticket in vm.tickets) ...[
                  _TicketCard(
                    ticket: ticket,
                    dateText: vm.formatTicketDate(ticket),
                    onChat: () => vm.openChat(ticket),
                    onResolve: ticket.status == TicketStatus.resolved
                        ? null
                        : () => vm.resolve(ticket),
                  ),
                  const SizedBox(height: YellowSpacing.sm),
                ],
              const SizedBox(height: YellowSpacing.lg),
              const Text('Perguntas frequentes',
                  style: YellowTypography.title3),
              const SizedBox(height: YellowSpacing.sm),
              for (final item in vm.faq)
                Container(
                  margin: const EdgeInsets.only(bottom: YellowSpacing.sm),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(YellowSpacing.radiusLg),
                    boxShadow: YellowShadows.xs,
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: ExpansionTile(
                      title:
                          Text(item.question, style: YellowTypography.bodyBold),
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

class _TicketCard extends StatelessWidget {
  const _TicketCard({
    required this.ticket,
    required this.dateText,
    required this.onChat,
    this.onResolve,
  });

  final SupportTicket ticket;
  final String dateText;
  final VoidCallback onChat;
  final VoidCallback? onResolve;

  BadgeTone get _tone => switch (ticket.status) {
        TicketStatus.open => BadgeTone.accent,
        TicketStatus.analyzing => BadgeTone.info,
        TicketStatus.resolved => BadgeTone.success,
      };

  IconData get _icon => switch (ticket.status) {
        TicketStatus.open => Icons.schedule_rounded,
        TicketStatus.analyzing => Icons.autorenew_rounded,
        TicketStatus.resolved => Icons.check_circle_rounded,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(YellowSpacing.md),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(YellowSpacing.radiusLg),
        boxShadow: YellowShadows.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(ticket.protocol, style: YellowTypography.bodyBold),
              ),
              CategoryBadge(
                label: ticket.status.label,
                tone: _tone,
                icon: _icon,
              ),
            ],
          ),
          const SizedBox(height: YellowSpacing.xs),
          Text(ticket.subject, style: YellowTypography.body),
          const SizedBox(height: YellowSpacing.xxs),
          Text(dateText, style: YellowTypography.caption),
          if (ticket.transactionId != null) ...[
            const SizedBox(height: YellowSpacing.xxs),
            Text(
              'Recarga #${ticket.transactionId}',
              style: YellowTypography.caption.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: YellowSpacing.sm),
          Row(
            children: [
              YellowButton(
                label: 'Conversar',
                icon: Icons.chat_rounded,
                variant: YellowButtonVariant.ghost,
                expanded: false,
                onPressed: onChat,
              ),
              if (onResolve != null) ...[
                const SizedBox(width: YellowSpacing.xs),
                YellowButton(
                  label: 'Resolver',
                  icon: Icons.task_alt_rounded,
                  variant: YellowButtonVariant.ghost,
                  expanded: false,
                  onPressed: onResolve,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
