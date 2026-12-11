import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

/// Compartilha via share sheet nativo e copia para a área de transferência
/// quando a plataforma não oferece compartilhamento.
/// Retorna `true` quando o conteúdo precisou ser copiado.
Future<bool> shareOrCopy(
  String text, {
  String? subject,
  String? title,
}) async {
  try {
    await SharePlus.instance.share(
      ShareParams(text: text, subject: subject, title: title),
    );
    return false;
  } catch (_) {
    await Clipboard.setData(ClipboardData(text: text));
    return true;
  }
}

String receiptShareText({
  required Transaction transaction,
  double? balanceAfter,
}) {
  final buffer = StringBuffer()
    ..writeln('Meu Transporte - Comprovante de recarga')
    ..writeln('------------------------------------')
    ..writeln('Valor: ${BrFormat.currency(transaction.amount)}')
    ..writeln(
      'Método: ${transaction.description.replaceFirst('Recarga ', '')}',
    )
    ..writeln('Data: ${BrFormat.dateTime(transaction.date)}')
    ..writeln('ID: #${transaction.id}');
  if (balanceAfter != null) {
    buffer.writeln('Saldo após: ${BrFormat.currency(balanceAfter)}');
  }
  buffer
    ..writeln('------------------------------------')
    ..writeln('Comprovante simulado para demonstração.');
  return buffer.toString();
}

String transactionsCsv(List<Transaction> transactions) {
  String quote(String value) => '"${value.replaceAll('"', '""')}"';

  final rows = <String>[
    'Data;Tipo;Descricao;Valor (R\$);ID',
    for (final transaction in transactions)
      [
        BrFormat.dateTime(transaction.date),
        transaction.isRecharge ? 'Recarga' : 'Passagem',
        quote(transaction.description),
        (transaction.isRecharge ? transaction.amount : -transaction.amount)
            .toStringAsFixed(2)
            .replaceAll('.', ','),
        quote(transaction.id),
      ].join(';'),
  ];
  return rows.join('\n');
}
