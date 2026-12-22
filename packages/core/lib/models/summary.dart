import 'balance.dart';

class CardTypes {
  static const comum = 'Comum';
  static const estudantil = 'Estudantil';
  static const idoso = 'Idoso';
  static const pcd = 'PCD';

  static const all = [comum, estudantil, idoso, pcd];

  static String normalize(String? value) {
    final v = (value ?? '').trim().toLowerCase();
    switch (v) {
      case 'comum':
      case 'normal':
      case 'regular':
        return comum;
      case 'estudantil':
      case 'estudante':
      case 'student':
        return estudantil;
      case 'idoso':
      case 'elderly':
      case 'senior':
        return idoso;
      case 'pcd':
      case 'deficiente':
      case 'pessoa com deficiência':
      case 'pessoa com deficiencia':
        return pcd;
      default:
        return value?.trim().isNotEmpty == true ? value!.trim() : estudantil;
    }
  }

  static String benefitLabel(String type) {
    switch (normalize(type)) {
      case comum:
        return 'Tarifa integral';
      case estudantil:
        return 'Meia tarifa (estudante)';
      case idoso:
        return 'Gratuidade (idoso)';
      case pcd:
        return 'Gratuidade (PCD)';
      default:
        return 'Benefício conforme cadastro';
    }
  }

  static double fareMultiplier(String type) {
    switch (normalize(type)) {
      case estudantil:
        return 0.5;
      case idoso:
      case pcd:
        return 0.0;
      case comum:
      default:
        return 1.0;
    }
  }
}

class Summary {
  const Summary({
    required this.balance,
    this.cardStatus = 'Ativo',
    this.cardType = CardTypes.estudantil,
    this.holderName = '',
    this.cardNumber = '',
  });

  final Balance balance;
  final String cardStatus;
  final String cardType;
  final String holderName;
  final String cardNumber;

  bool get isActive {
    final s = cardStatus.toLowerCase();
    return s == 'ativo' || s == 'active';
  }

  String get cardTypeLabel => CardTypes.normalize(cardType);
  String get benefitLabel => CardTypes.benefitLabel(cardType);

  factory Summary.fromJson(Map<String, dynamic> json) {
    final rawBalance =
        json['balance'] ?? json['saldo'] ?? json['current_balance'];
    return Summary(
      balance: Balance.fromJson(rawBalance),
      cardStatus: '${json['card_status'] ?? json['status'] ?? 'Ativo'}',
      cardType: CardTypes.normalize(
          '${json['card_type'] ?? json['type'] ?? CardTypes.estudantil}'),
      holderName: '${json['holder_name'] ?? json['name'] ?? ''}',
      cardNumber: '${json['card_number'] ?? ''}',
    );
  }
}
