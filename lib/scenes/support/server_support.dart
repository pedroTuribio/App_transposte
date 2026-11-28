class FaqItem {
  const FaqItem({required this.question, required this.answer});

  final String question;
  final String answer;
}

abstract class ServerSupport {
  List<FaqItem> loadFaq();

  Future<String> openTicket({
    required String subject,
    required String message,
  });
}

class ServerSupportImpl implements ServerSupport {
  const ServerSupportImpl();

  @override
  List<FaqItem> loadFaq() => const [
        FaqItem(
          question: 'A recarga não apareceu no saldo?',
          answer:
              'Aguarde alguns segundos e puxe a lista para baixo para atualizar. Se o valor continuar ausente, abra um chamado com o ID do comprovante.',
        ),
        FaqItem(
          question: 'O QR Code Pix é real?',
          answer:
              'Não. Esta é uma demonstração: o QR é gerado localmente e nenhum pagamento é cobrado.',
        ),
        FaqItem(
          question: 'Como vejo os detalhes de uma recarga?',
          answer:
              'Toque em qualquer recarga na lista de movimentações da aba Cartão. Passagens não possuem detalhe.',
        ),
      ];

  @override
  Future<String> openTicket({
    required String subject,
    required String message,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    final stamp = DateTime.now().millisecondsSinceEpoch.toString();
    return 'SUP-${stamp.substring(stamp.length - 6)}';
  }
}
