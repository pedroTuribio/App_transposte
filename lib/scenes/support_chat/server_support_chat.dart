enum ChatSender { attendant, user }

class ChatMessage {
  const ChatMessage({
    required this.text,
    required this.sender,
    required this.time,
  });

  final String text;
  final ChatSender sender;
  final DateTime time;
}

abstract class ServerSupportChat {
  List<ChatMessage> initialMessages({required String protocol});

  Future<String> reply({required String message});
}

class ServerSupportChatImpl implements ServerSupportChat {
  const ServerSupportChatImpl();

  @override
  List<ChatMessage> initialMessages({required String protocol}) => [
        ChatMessage(
          text:
              'Olá! Sou Marina, atendente Yellow. Protocolo $protocol. Já estou verificando seu chamado.',
          sender: ChatSender.attendant,
          time: DateTime.now(),
        ),
      ];

  @override
  Future<String> reply({required String message}) async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    final text = message.toLowerCase();
    if (text.contains('saldo') || text.contains('recarga')) {
      return 'Entendi. Confirmei a recarga pelo protocolo e o saldo deve aparecer em instantes. Se continuar assim, reenvie o ID do comprovante.';
    }
    if (text.contains('pix') || text.contains('qr')) {
      return 'O QR Code é apenas uma simulação para a apresentação, sem cobrança real.';
    }
    if (text.contains('obrigad')) {
      return 'Disponha! Se precisar de mais alguma coisa, estou por aqui.';
    }
    return 'Recebi sua mensagem e registrei no atendimento. Em instantes trago uma atualização.';
  }
}
