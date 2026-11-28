import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import 'server_support_chat.dart';
import 'support_chat_view_model.dart';

class SupportChatView extends StatefulWidget {
  const SupportChatView({super.key, required this.viewModel});
  final SupportChatViewModel viewModel;

  @override
  State<SupportChatView> createState() => _SupportChatViewState();
}

class _SupportChatViewState extends State<SupportChatView> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();

  static const _suggestions = [
    'Saldo não atualizou',
    'Como funciona o Pix?',
    'Obrigado',
  ];

  SupportChatViewModel get vm => widget.viewModel;

  @override
  void initState() {
    super.initState();
    vm.addListener(_scrollToEnd);
  }

  @override
  void dispose() {
    vm.removeListener(_scrollToEnd);
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
    });
  }

  void _send([String? text]) {
    final value = (text ?? _messageController.text).trim();
    if (value.isEmpty || vm.isTyping) return;
    _messageController.clear();
    FocusScope.of(context).unfocus();
    vm.send(value);
  }

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surface;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: YellowSpacing.sm,
        leading: IconButton(
          tooltip: 'Voltar',
          onPressed: vm.goBack,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: YellowColors.yellow500,
              child: const Icon(Icons.support_agent_rounded,
                  color: YellowColors.blue900),
            ),
            const SizedBox(width: YellowSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Atendente Yellow',
                      style: YellowTypography.bodyBold),
                  Text(
                    'Protocolo ${vm.protocol} · Online',
                    style: YellowTypography.caption,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListenableBuilder(
              listenable: vm,
              builder: (context, _) => ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(YellowSpacing.lg),
                itemCount: vm.messages.length + (vm.isTyping ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == vm.messages.length) {
                    return _TypingBubble(surface: surface);
                  }
                  return _MessageBubble(message: vm.messages[index]);
                },
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(
              YellowSpacing.md,
              YellowSpacing.sm,
              YellowSpacing.md,
              YellowSpacing.md,
            ),
            decoration: BoxDecoration(
              color: surface,
              boxShadow: YellowShadows.sm,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: YellowSpacing.xs,
                  children: [
                    for (final suggestion in _suggestions)
                      ActionChip(
                        label: Text(suggestion,
                            style: YellowTypography.caption),
                        onPressed: vm.isTyping ? null : () => _send(suggestion),
                      ),
                  ],
                ),
                const SizedBox(height: YellowSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _messageController,
                        minLines: 1,
                        maxLines: 3,
                        enabled: !vm.isTyping,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _send(),
                        decoration: InputDecoration(
                          hintText: 'Escreva sua mensagem',
                          filled: true,
                          fillColor: Theme.of(context).colorScheme.surface,
                          border: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(YellowSpacing.radiusMd),
                            borderSide: const BorderSide(
                                color: YellowColors.neutral200),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: YellowSpacing.sm),
                    CircleAvatar(
                      backgroundColor: YellowColors.yellow500,
                      child: IconButton(
                        tooltip: 'Enviar',
                        onPressed: vm.isTyping ? null : () => _send(),
                        icon: const Icon(Icons.send_rounded,
                            color: YellowColors.blue900),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});
  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.sender == ChatSender.user;
    final maxWidth = MediaQuery.of(context).size.width * 0.78;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: YellowSpacing.sm),
        padding: const EdgeInsets.symmetric(
          horizontal: YellowSpacing.md,
          vertical: YellowSpacing.sm,
        ),
        constraints: BoxConstraints(maxWidth: maxWidth),
        decoration: BoxDecoration(
          color: isUser
              ? YellowColors.yellow500
              : Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(YellowSpacing.radiusLg),
            topRight: const Radius.circular(YellowSpacing.radiusLg),
            bottomLeft:
                Radius.circular(isUser ? YellowSpacing.radiusLg : YellowSpacing.xs),
            bottomRight:
                Radius.circular(isUser ? YellowSpacing.xs : YellowSpacing.radiusLg),
          ),
          boxShadow: isUser ? null : YellowShadows.xs,
        ),
        child: Column(
          crossAxisAlignment:
              isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(
              message.text,
              style: isUser
                  ? YellowTypography.bodyBold
                      .copyWith(color: YellowColors.blue900)
                  : YellowTypography.body,
            ),
            const SizedBox(height: YellowSpacing.xxs),
            Text(
              _hour(message.time),
              style: YellowTypography.caption.copyWith(
                color: isUser ? YellowColors.blue700 : YellowColors.neutral500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _hour(DateTime time) =>
      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble({required this.surface});
  final Color surface;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: YellowSpacing.sm),
        padding: const EdgeInsets.symmetric(
          horizontal: YellowSpacing.md,
          vertical: YellowSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(YellowSpacing.radiusLg),
          boxShadow: YellowShadows.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 12,
              height: 12,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: YellowSpacing.sm),
            Text('Atendente digitando...', style: YellowTypography.caption),
          ],
        ),
      ),
    );
  }
}
