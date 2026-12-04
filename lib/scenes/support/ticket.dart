enum TicketStatus {
  open('Aberto'),
  analyzing('Em análise'),
  resolved('Resolvido');

  const TicketStatus(this.label);

  final String label;

  static TicketStatus fromName(String? value) {
    return TicketStatus.values.firstWhere(
      (status) => status.name == value,
      orElse: () => TicketStatus.open,
    );
  }
}

class SupportTicket {
  const SupportTicket({
    required this.protocol,
    required this.subject,
    required this.message,
    required this.createdAt,
    this.status = TicketStatus.open,
    this.transactionId,
  });

  final String protocol;
  final String subject;
  final String message;
  final DateTime createdAt;
  final TicketStatus status;
  final String? transactionId;

  SupportTicket copyWith({TicketStatus? status}) => SupportTicket(
        protocol: protocol,
        subject: subject,
        message: message,
        createdAt: createdAt,
        status: status ?? this.status,
        transactionId: transactionId,
      );

  Map<String, Object?> toJson() => {
        'protocol': protocol,
        'subject': subject,
        'message': message,
        'createdAt': createdAt.toIso8601String(),
        'status': status.name,
        'transactionId': transactionId,
      };

  factory SupportTicket.fromJson(Map<String, Object?> json) => SupportTicket(
        protocol: json['protocol'] as String? ?? 'SUP-000000',
        subject: json['subject'] as String? ?? '',
        message: json['message'] as String? ?? '',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
        status: TicketStatus.fromName(json['status'] as String?),
        transactionId: json['transactionId'] as String?,
      );
}

class SupportDraft {
  const SupportDraft({this.subject, this.message, this.transactionId});

  final String? subject;
  final String? message;
  final String? transactionId;
}
