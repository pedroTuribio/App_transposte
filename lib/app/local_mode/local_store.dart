import 'dart:convert';

import 'package:core/core.dart';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalAccount {
  LocalAccount({
    required this.id,
    required this.name,
    required this.email,
    required this.cpf,
    required this.registration,
    required this.cardNumber,
    required this.passwordHash,
    required this.balance,
    required this.transactions,
    this.cardStatus = 'Ativo',
    this.cardType = CardTypes.estudantil,
  });

  final String id;
  final String name;
  final String email;
  final String cpf;
  final String registration;
  final String cardNumber;
  final String cardStatus;
  final String cardType;
  String passwordHash;
  double balance;
  final List<Transaction> transactions;

  User toUser() => User(
        id: id,
        name: name,
        email: email,
        cpf: cpf,
        registration: registration,
      );

  Summary toSummary() => Summary(
        balance: Balance(amount: balance),
        cardStatus: cardStatus,
        cardType: cardType,
        holderName: name,
        cardNumber: cardNumber,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'cpf': cpf,
        'registration': registration,
        'cardNumber': cardNumber,
        'cardStatus': cardStatus,
        'cardType': cardType,
        'passwordHash': passwordHash,
        'balance': balance,
        'transactions': transactions.map(_transactionToJson).toList(),
      };

  factory LocalAccount.fromJson(Map<String, dynamic> json) {
    final rawTransactions = json['transactions'];
    final transactions = rawTransactions is List
        ? rawTransactions
            .whereType<Map>()
            .map(
                (item) => Transaction.fromJson(Map<String, dynamic>.from(item)))
            .toList()
        : <Transaction>[];
    return LocalAccount(
      id: '${json['id'] ?? ''}',
      name: '${json['name'] ?? ''}',
      email: '${json['email'] ?? ''}',
      cpf: '${json['cpf'] ?? ''}',
      registration: '${json['registration'] ?? ''}',
      cardNumber: '${json['cardNumber'] ?? ''}',
      cardStatus: '${json['cardStatus'] ?? 'Ativo'}',
      cardType:
          CardTypes.normalize('${json['cardType'] ?? CardTypes.estudantil}'),
      passwordHash: '${json['passwordHash'] ?? ''}',
      balance: parseDouble(json['balance']),
      transactions: transactions,
    );
  }
}

class LocalStore {
  LocalStore(this._storage);

  static const _accountsKey = 'local_mode.accounts.v1';

  final SessionStorage _storage;

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  String _hashPassword(String cpf, String password) =>
      sha256.convert(utf8.encode('$cpf::$password')).toString();

  Future<List<LocalAccount>> _readAccounts() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_accountsKey);
    if (raw == null || raw.isEmpty) {
      final accounts = _demoAccounts();
      await _writeAccounts(accounts);
      return accounts;
    }

    List<LocalAccount> accounts;
    try {
      final decoded = jsonDecode(raw);
      accounts = decoded is List
          ? decoded
              .whereType<Map>()
              .map((item) => LocalAccount.fromJson(
                    Map<String, dynamic>.from(item),
                  ))
              .toList()
          : <LocalAccount>[];
    } catch (_) {
      accounts = <LocalAccount>[];
    }

    final merged = _mergeDemos(accounts);
    if (merged.length != accounts.length) {
      await _writeAccounts(merged);
    }
    return merged;
  }

  Future<void> _writeAccounts(List<LocalAccount> accounts) async {
    final prefs = await _prefs;
    await prefs.setString(
      _accountsKey,
      jsonEncode(accounts.map((account) => account.toJson()).toList()),
    );
  }

  List<LocalAccount> _mergeDemos(List<LocalAccount> accounts) {
    final known = accounts.map((account) => account.cpf).toSet();
    return [
      ...accounts,
      ..._demoAccounts().where((account) => !known.contains(account.cpf)),
    ];
  }

  Future<Result<LocalAccount>> _currentAccount() async {
    final session = await _storage.readSession();
    final cpf = CpfUtils.digitsOnly(session?.cpf ?? '');
    if (cpf.isEmpty) {
      return const Failure<LocalAccount>(
        AppException('Sessão local expirada.', statusCode: 401),
      );
    }
    final accounts = await _readAccounts();
    for (final account in accounts) {
      if (account.cpf == cpf) return Success<LocalAccount>(account);
    }
    return const Failure<LocalAccount>(
      AppException('Sessão local expirada.', statusCode: 401),
    );
  }

  Future<Result<void>> login({
    required String cpf,
    required String password,
  }) async {
    final digits = CpfUtils.digitsOnly(cpf);
    final accounts = await _readAccounts();
    LocalAccount? account;
    for (final candidate in accounts) {
      if (candidate.cpf == digits) {
        account = candidate;
        break;
      }
    }
    if (account == null ||
        account.passwordHash != _hashPassword(digits, password)) {
      return const Failure<void>(
        AppException('CPF ou senha inválidos.', statusCode: 401),
      );
    }
    await _storage.saveSession(
      AuthSession(
        token: 'local:$digits',
        email: account.email,
        cpf: digits,
      ),
    );
    return const Success<void>(null);
  }

  Future<Result<void>> register({
    required String name,
    required String cpf,
    required String password,
    String cardType = CardTypes.estudantil,
  }) async {
    final digits = CpfUtils.digitsOnly(cpf);
    if (!CpfUtils.isValid(digits)) {
      return const Failure<void>(
          AppException('CPF inválido.', statusCode: 400));
    }
    final accounts = await _readAccounts();
    if (accounts.any((account) => account.cpf == digits)) {
      return const Failure<void>(
        AppException('Cadastro já existente.', statusCode: 409),
      );
    }

    final id = accounts.length + 1;
    final type = CardTypes.normalize(cardType);
    final account = LocalAccount(
      id: '$id',
      name: name.trim(),
      email: '$digits@transporte.dev',
      cpf: digits,
      registration: '202600${100 + id}',
      cardNumber: '2026 0010 ${id.toString().padLeft(4, '0')} 0001',
      cardType: type,
      passwordHash: _hashPassword(digits, password),
      balance: 25,
      transactions: [],
    );
    accounts.add(account);
    await _writeAccounts(accounts);
    await _storage.saveSession(
      AuthSession(
        token: 'local:$digits',
        email: account.email,
        cpf: digits,
      ),
    );
    return const Success<void>(null);
  }

  Future<Result<Summary>> loadSummary() async {
    final account = await _currentAccount();
    return account.map((data) => data.toSummary());
  }

  Future<Result<List<Transaction>>> loadTransactions() async {
    final account = await _currentAccount();
    return account.map((data) {
      final list = List<Transaction>.from(data.transactions)
        ..sort((a, b) => b.date.compareTo(a.date));
      return list;
    });
  }

  Future<Result<RechargeResult>> recharge({
    required double amount,
    required String method,
  }) async {
    if (amount < 1 || amount > 1000) {
      return const Failure<RechargeResult>(
        AppException('Informe um valor entre R\$ 1,00 e R\$ 1.000,00.',
            statusCode: 400),
      );
    }
    final current = await _currentAccount();
    if (current is Failure<LocalAccount>) {
      return Failure<RechargeResult>(current.error);
    }

    final accounts = await _readAccounts();
    final session = await _storage.readSession();
    final cpf = CpfUtils.digitsOnly(session?.cpf ?? '');
    final index = accounts.indexWhere((account) => account.cpf == cpf);
    if (index < 0) {
      return const Failure<RechargeResult>(
        AppException('Sessão local expirada.', statusCode: 401),
      );
    }

    final account = accounts[index];
    final rounded = (amount * 100).round() / 100;
    account.balance = ((account.balance + rounded) * 100).round() / 100;
    final transaction = Transaction(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      description: 'Recarga $method',
      amount: rounded,
      type: TransactionType.recharge,
      date: DateTime.now(),
    );
    account.transactions.add(transaction);
    await _writeAccounts(accounts);

    return Success<RechargeResult>(
      RechargeResult(
        balance: Balance(amount: account.balance),
        transaction: transaction,
      ),
    );
  }

  Future<Result<User>> loadUser() async {
    final account = await _currentAccount();
    return account.map((data) => data.toUser());
  }

  Future<Result<void>> setPassword({required String password}) async {
    if (password.length < 6) {
      return const Failure<void>(
        AppException('A senha deve ter ao menos 6 caracteres.',
            statusCode: 400),
      );
    }
    final current = await _currentAccount();
    if (current is Failure<LocalAccount>) {
      return Failure<void>(current.error);
    }

    final accounts = await _readAccounts();
    final session = await _storage.readSession();
    final cpf = CpfUtils.digitsOnly(session?.cpf ?? '');
    final index = accounts.indexWhere((account) => account.cpf == cpf);
    if (index < 0) {
      return const Failure<void>(
        AppException('Sessão local expirada.', statusCode: 401),
      );
    }

    accounts[index].passwordHash = _hashPassword(cpf, password);
    await _writeAccounts(accounts);
    return const Success<void>(null);
  }

  Future<void> clearSession() => _storage.clearSession();

  List<LocalAccount> _demoAccounts() {
    return [
      LocalAccount(
        id: '1',
        name: 'Pedro',
        email: 'pedro@gmail.com',
        cpf: '39053344705',
        registration: '202600101',
        cardNumber: '2026 0010 1001 4821',
        cardType: CardTypes.estudantil,
        passwordHash: _hashPassword('39053344705', '123456'),
        balance: 65,
        transactions: [
          Transaction(
            id: '12',
            description: 'Recarga Outubro',
            amount: 40,
            type: TransactionType.recharge,
            date: DateTime(2026, 10, 10, 11),
          ),
          Transaction(
            id: '13',
            description: 'Passagem - Linha 204',
            amount: 5,
            type: TransactionType.trip,
            date: DateTime(2026, 10, 18, 7, 45),
          ),
          Transaction(
            id: '1',
            description: 'Recarga Pix',
            amount: 80,
            type: TransactionType.recharge,
            date: DateTime(2026, 11, 2, 10, 15),
          ),
          Transaction(
            id: '2',
            description: 'Passagem - Linha 101',
            amount: 5,
            type: TransactionType.trip,
            date: DateTime(2026, 11, 5, 7, 20),
          ),
          Transaction(
            id: '3',
            description: 'Passagem - Linha 204',
            amount: 5,
            type: TransactionType.trip,
            date: DateTime(2026, 11, 12, 18, 10),
          ),
          Transaction(
            id: '4',
            description: 'Passagem - Linha 101',
            amount: 5,
            type: TransactionType.trip,
            date: DateTime(2026, 11, 20, 7, 25),
          ),
        ],
      ),
      LocalAccount(
        id: '2',
        name: 'Brunna',
        email: 'brunna@gmail.com',
        cpf: '48291573050',
        registration: '202600102',
        cardNumber: '2026 0010 2002 7394',
        cardType: CardTypes.comum,
        passwordHash: _hashPassword('48291573050', '123456'),
        balance: 54.5,
        transactions: [
          Transaction(
            id: '14',
            description: 'Recarga Outubro',
            amount: 30,
            type: TransactionType.recharge,
            date: DateTime(2026, 10, 12, 9, 15),
          ),
          Transaction(
            id: '15',
            description: 'Passagem - Linha 302',
            amount: 2.75,
            type: TransactionType.trip,
            date: DateTime(2026, 10, 22, 14, 20),
          ),
          Transaction(
            id: '5',
            description: 'Recarga Terminal',
            amount: 60,
            type: TransactionType.recharge,
            date: DateTime(2026, 11, 3, 8, 40),
          ),
          Transaction(
            id: '6',
            description: 'Passagem - Linha 302',
            amount: 2.75,
            type: TransactionType.trip,
            date: DateTime(2026, 11, 8, 13, 5),
          ),
          Transaction(
            id: '7',
            description: 'Passagem - Linha 302',
            amount: 2.75,
            type: TransactionType.trip,
            date: DateTime(2026, 11, 18, 17, 50),
          ),
        ],
      ),
      LocalAccount(
        id: '3',
        name: 'Ana Souza',
        email: 'ana@carteira.dev',
        cpf: '12345678909',
        registration: '202600103',
        cardNumber: '2026 0010 3003 5510',
        cardType: CardTypes.idoso,
        passwordHash: _hashPassword('12345678909', '123456'),
        balance: 42.5,
        transactions: [
          Transaction(
            id: '8',
            description: 'Recarga',
            amount: 50,
            type: TransactionType.recharge,
            date: DateTime(2026, 11, 1, 9),
          ),
          Transaction(
            id: '9',
            description: 'Passagem - Linha 101',
            amount: 2.5,
            type: TransactionType.trip,
            date: DateTime(2026, 11, 3, 7, 15),
          ),
          Transaction(
            id: '10',
            description: 'Passagem - Linha 101',
            amount: 2.5,
            type: TransactionType.trip,
            date: DateTime(2026, 11, 3, 12, 40),
          ),
          Transaction(
            id: '11',
            description: 'Passagem - Linha 205',
            amount: 2.5,
            type: TransactionType.trip,
            date: DateTime(2026, 11, 4, 7, 10),
          ),
        ],
      ),
    ];
  }
}

Map<String, dynamic> _transactionToJson(Transaction transaction) => {
      'id': transaction.id,
      'description': transaction.description,
      'amount': transaction.amount,
      'type': transaction.type.name,
      'date': transaction.date.toUtc().toIso8601String(),
    };
