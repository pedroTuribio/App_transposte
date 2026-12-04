import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../app/app_navigator.dart';
import 'home_view_model.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key, required this.viewModel});
  final HomeViewModel viewModel;

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  HomeViewModel get vm => widget.viewModel;

  @override
  void initState() {
    super.initState();
    vm.load();
  }

  @override
  void dispose() {
    vm.dispose();
    super.dispose();
  }

  Future<void> _openRechargeSheet() async {
    final result = await showModalBottomSheet<RechargeResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(YellowSpacing.radiusXl),
        ),
      ),
      builder: (context) => _RechargeSheet(viewModel: vm),
    );
    if (!mounted || result == null) return;
    await _showReceipt(result);
  }

  Future<void> _copyId(BuildContext context, String id) async {
    await Clipboard.setData(ClipboardData(text: id));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('ID da recarga copiado.')),
      );
  }

  Future<void> _showReceipt(RechargeResult result) async {
    await showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        insetPadding: const EdgeInsets.symmetric(
          horizontal: YellowSpacing.lg,
          vertical: YellowSpacing.md,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(YellowSpacing.radiusXl),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(YellowSpacing.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: YellowColors.success.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        color: YellowColors.success,
                      ),
                    ),
                    const SizedBox(width: YellowSpacing.md),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Recarga concluída',
                            style: YellowTypography.title3,
                          ),
                          SizedBox(height: YellowSpacing.xxs),
                          Text(
                            'Seu saldo foi atualizado com sucesso.',
                            style: YellowTypography.caption,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Fechar',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: YellowSpacing.sm),
                _ReceiptContent(
                  transaction: result.transaction,
                  balanceAfter: result.balance.amount,
                ),
                const SizedBox(height: YellowSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: YellowButton(
                        label: 'Copiar ID',
                        icon: Icons.copy_rounded,
                        variant: YellowButtonVariant.outline,
                        onPressed: () =>
                            _copyId(context, result.transaction.id),
                      ),
                    ),
                    const SizedBox(width: YellowSpacing.sm),
                    Expanded(
                      child: YellowButton(
                        label: 'Fechar',
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: YellowSpacing.sm),
                YellowButton(
                  label: 'Preciso de ajuda com esta recarga',
                  icon: Icons.support_agent_rounded,
                  variant: YellowButtonVariant.ghost,
                  onPressed: () {
                    Navigator.of(context).pop();
                    vm.openSupportForTransaction(result.transaction);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showTransactionDetail(Transaction transaction) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(YellowSpacing.radiusXl),
        ),
      ),
      builder: (context) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          YellowSpacing.lg,
          YellowSpacing.sm,
          YellowSpacing.lg,
          YellowSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _SheetHandle(),
            const SizedBox(height: YellowSpacing.md),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Detalhes da recarga',
                    style: YellowTypography.title3,
                  ),
                ),
                IconButton(
                  tooltip: 'Fechar',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: YellowSpacing.sm),
            _ReceiptContent(transaction: transaction),
            const SizedBox(height: YellowSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: YellowButton(
                    label: 'Copiar ID',
                    icon: Icons.copy_rounded,
                    variant: YellowButtonVariant.outline,
                    onPressed: () => _copyId(context, transaction.id),
                  ),
                ),
                const SizedBox(width: YellowSpacing.sm),
                Expanded(
                  child: YellowButton(
                    label: 'Fechar',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: YellowSpacing.sm),
            YellowButton(
              label: 'Preciso de ajuda com esta recarga',
              icon: Icons.support_agent_rounded,
              variant: YellowButtonVariant.ghost,
              onPressed: () {
                Navigator.of(context).pop();
                vm.openSupportForTransaction(transaction);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: vm,
          builder: (context, _) => switch (vm.status) {
            HomeStatus.loading =>
              const Center(child: CircularProgressIndicator()),
            HomeStatus.error => _ErrorState(
                message: vm.errorMessage ?? 'Erro ao carregar.',
                onRetry: vm.load,
              ),
            HomeStatus.ready => _buildContent(context),
          },
        ),
      ),
      bottomNavigationBar: YellowNavigationBar(
        items: appNavItems,
        currentIndex: 0,
        onTap: vm.onTabSelected,
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final summary = vm.summary!;
    final transactions = vm.transactions;
    return RefreshIndicator(
      onRefresh: vm.refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(YellowSpacing.lg),
        children: [
          Text('Olá, ${vm.greetingName} 👋', style: YellowTypography.title2),
          const SizedBox(height: YellowSpacing.xs),
          const Text('Confira o saldo do seu cartão estudantil.',
              style: YellowTypography.body),
          const SizedBox(height: YellowSpacing.lg),
          BalanceCard(
            balanceText: vm.balanceText,
            holderName: summary.holderName,
            cardNumber: summary.cardNumber,
            statusLabel: summary.isActive
                ? '${summary.cardStatus} · ${summary.cardType}'
                : summary.cardStatus,
            cardTypeLabel: summary.cardType,
            isActive: summary.isActive,
          ),
          const SizedBox(height: YellowSpacing.lg),
          Row(
            children: [
              Expanded(
                child: _Shortcut(
                  icon: Icons.refresh_rounded,
                  label: 'Atualizar',
                  onTap: vm.refresh,
                ),
              ),
              const SizedBox(width: YellowSpacing.sm),
              Expanded(
                child: _Shortcut(
                  icon: Icons.add_card_rounded,
                  label: 'Recarga',
                  onTap: _openRechargeSheet,
                ),
              ),
              const SizedBox(width: YellowSpacing.sm),
              Expanded(
                child: _Shortcut(
                  icon: Icons.person_rounded,
                  label: 'Perfil',
                  onTap: vm.onProfileTap,
                ),
              ),
            ],
          ),
          const SizedBox(height: YellowSpacing.lg),
          _StatementEntry(onTap: vm.onStatementTap),
          const SizedBox(height: YellowSpacing.lg),
          const Text('Histórico', style: YellowTypography.title3),
          const SizedBox(height: YellowSpacing.sm),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('Todos'),
                  selected: vm.selectedMonth == null,
                  onSelected: (_) => vm.selectMonth(null),
                ),
                for (final month in vm.months) ...[
                  const SizedBox(width: YellowSpacing.sm),
                  ChoiceChip(
                    label: Text(vm.monthLabel(month)),
                    selected: vm.selectedMonth == month,
                    onSelected: (_) => vm.selectMonth(month),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: YellowSpacing.md),
          if (vm.transactionsError != null)
            Padding(
              padding: const EdgeInsets.only(bottom: YellowSpacing.md),
              child: CategoryBadge(
                label: vm.transactionsError!,
                tone: BadgeTone.danger,
                icon: Icons.error_outline,
              ),
            ),
          if (transactions.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: YellowSpacing.xl),
              child: Center(child: Text('Nenhuma movimentação neste período.')),
            )
          else
            for (final t in transactions)
              _TransactionTile(
                transaction: t,
                amountText: vm.formatAmount(t),
                dateText: vm.formatDate(t),
                onTap: t.isRecharge ? () => _showTransactionDetail(t) : null,
              ),
        ],
      ),
    );
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut(
      {required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surface,
      borderRadius: BorderRadius.circular(YellowSpacing.radiusLg),
      child: InkWell(
        borderRadius: BorderRadius.circular(YellowSpacing.radiusLg),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: YellowSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(YellowSpacing.radiusLg),
            boxShadow: YellowShadows.sm,
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(YellowSpacing.sm),
                decoration: const BoxDecoration(
                    color: YellowColors.yellow100, shape: BoxShape.circle),
                child: Icon(icon, color: YellowColors.orange600),
              ),
              const SizedBox(height: YellowSpacing.sm),
              Text(label, style: YellowTypography.bodyBold),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatementEntry extends StatelessWidget {
  const _StatementEntry({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(YellowSpacing.radiusLg),
        boxShadow: YellowShadows.sm,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(YellowSpacing.radiusLg),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(YellowSpacing.radiusLg),
          child: Padding(
            padding: const EdgeInsets.all(YellowSpacing.md),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(YellowSpacing.sm),
                  decoration: const BoxDecoration(
                      color: YellowColors.yellow100, shape: BoxShape.circle),
                  child: const Icon(Icons.receipt_long_rounded,
                      color: YellowColors.orange600),
                ),
                const SizedBox(width: YellowSpacing.md),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Ver extrato completo',
                          style: YellowTypography.bodyBold),
                      Text('Filtros por período e tipo',
                          style: YellowTypography.caption),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({
    required this.transaction,
    required this.amountText,
    required this.dateText,
    this.onTap,
  });

  final Transaction transaction;
  final String amountText;
  final String dateText;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isRecharge = transaction.isRecharge;
    final color = isRecharge ? YellowColors.success : YellowColors.error;
    return Container(
      margin: const EdgeInsets.only(bottom: YellowSpacing.sm),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(YellowSpacing.radiusLg),
        boxShadow: YellowShadows.xs,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(YellowSpacing.radiusLg),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(YellowSpacing.radiusLg),
          child: Padding(
            padding: const EdgeInsets.all(YellowSpacing.md),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: color.withValues(alpha: 0.12),
                  child: Icon(
                    isRecharge
                        ? Icons.arrow_downward_rounded
                        : Icons.directions_bus_rounded,
                    color: color,
                  ),
                ),
                const SizedBox(width: YellowSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(transaction.description,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: YellowTypography.bodyBold),
                      Text(dateText, style: YellowTypography.caption),
                    ],
                  ),
                ),
                const SizedBox(width: YellowSpacing.sm),
                Text(amountText,
                    style: YellowTypography.bodyBold.copyWith(color: color)),
                if (onTap != null) ...[
                  const SizedBox(width: YellowSpacing.xs),
                  const Icon(Icons.chevron_right_rounded, size: 18),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(YellowSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded, size: 56),
            const SizedBox(height: YellowSpacing.md),
            Text(message,
                textAlign: TextAlign.center, style: YellowTypography.bodyLarge),
            const SizedBox(height: YellowSpacing.lg),
            YellowButton(
              label: 'Tentar novamente',
              expanded: false,
              icon: Icons.refresh_rounded,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}

class _ReceiptContent extends StatelessWidget {
  const _ReceiptContent({
    required this.transaction,
    this.balanceAfter,
  });

  final Transaction transaction;
  final double? balanceAfter;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dividerColor =
        isDark ? YellowColors.darkOutline : YellowColors.neutral200;
    final noteColor =
        isDark ? YellowColors.neutral300 : YellowColors.neutral500;
    final method = transaction.description.replaceFirst('Recarga ', '');

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _AmountHero(amount: transaction.amount),
        const SizedBox(height: YellowSpacing.md),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(YellowSpacing.radiusLg),
            border: Border.all(color: dividerColor),
          ),
          child: Column(
            children: [
              _ReceiptRow(
                icon: Icons.payments_outlined,
                label: 'Método',
                value: method,
              ),
              Divider(height: 1, thickness: 1, color: dividerColor),
              _ReceiptRow(
                icon: Icons.calendar_today_outlined,
                label: 'Data',
                value: BrFormat.dateTime(transaction.date),
              ),
              Divider(height: 1, thickness: 1, color: dividerColor),
              _ReceiptRow(
                icon: Icons.confirmation_number_outlined,
                label: 'ID da transação',
                value: '#${transaction.id}',
              ),
              if (balanceAfter != null) ...[
                Divider(height: 1, thickness: 1, color: dividerColor),
                _ReceiptRow(
                  icon: Icons.account_balance_wallet_outlined,
                  label: 'Saldo após',
                  value: BrFormat.currency(balanceAfter!),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: YellowSpacing.sm),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline_rounded, size: 15, color: noteColor),
            const SizedBox(width: YellowSpacing.sm),
            Expanded(
              child: Text(
                'Comprovante simulado para demonstração.',
                style: YellowTypography.caption.copyWith(color: noteColor),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _AmountHero extends StatelessWidget {
  const _AmountHero({required this.amount});

  final double amount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(YellowSpacing.md),
      decoration: BoxDecoration(
        color: YellowColors.blue900,
        borderRadius: BorderRadius.circular(YellowSpacing.radiusLg),
        boxShadow: YellowShadows.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const _StatusPill(),
              const Spacer(),
              Icon(
                Icons.receipt_long_rounded,
                size: 28,
                color: Colors.white.withValues(alpha: 0.22),
              ),
            ],
          ),
          const SizedBox(height: YellowSpacing.md),
          Text(
            'Valor da recarga',
            style: YellowTypography.caption.copyWith(
              color: Colors.white.withValues(alpha: 0.72),
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: YellowSpacing.xs),
          Text(
            BrFormat.currency(amount),
            style: YellowTypography.title1.copyWith(
              color: Colors.white,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: YellowSpacing.sm,
        vertical: YellowSpacing.xxs + 2,
      ),
      decoration: BoxDecoration(
        color: YellowColors.yellow500.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(YellowSpacing.radiusPill),
        border: Border.all(
          color: YellowColors.yellow500.withValues(alpha: 0.38),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.check_circle_rounded,
            size: 13,
            color: YellowColors.yellow500,
          ),
          const SizedBox(width: YellowSpacing.xs),
          Text(
            'Concluída',
            style: YellowTypography.caption.copyWith(
              color: YellowColors.yellow500,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _SheetHandle extends StatelessWidget {
  const _SheetHandle();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: isDark ? YellowColors.darkOutline : YellowColors.neutral300,
          borderRadius: BorderRadius.circular(YellowSpacing.radiusPill),
        ),
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelColor =
        isDark ? YellowColors.neutral300 : YellowColors.neutral500;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: YellowSpacing.md,
        vertical: YellowSpacing.sm + YellowSpacing.xs,
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: labelColor),
          const SizedBox(width: YellowSpacing.md),
          Expanded(
            child: Text(
              label,
              style: YellowTypography.caption.copyWith(color: labelColor),
            ),
          ),
          const SizedBox(width: YellowSpacing.sm),
          Flexible(
            child: Text(
              value,
              style: YellowTypography.bodyBold,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}

class _RechargeSheet extends StatefulWidget {
  const _RechargeSheet({required this.viewModel});
  final HomeViewModel viewModel;

  @override
  State<_RechargeSheet> createState() => _RechargeSheetState();
}

class _RechargeSheetState extends State<_RechargeSheet> {
  final _amountController = TextEditingController(text: '20,00');
  final _cardNumberController = TextEditingController();
  final _cardExpiryController = TextEditingController();
  final _cardCvvController = TextEditingController();
  String _selectedMethod = HomeViewModel.rechargeMethods.first;
  String? _amountError;
  String? _cardError;
  String? _submitError;
  bool _submitting = false;

  @override
  void dispose() {
    _amountController.dispose();
    _cardNumberController.dispose();
    _cardExpiryController.dispose();
    _cardCvvController.dispose();
    super.dispose();
  }

  double? get _parsedAmount {
    final value = parseDouble(_amountController.text.trim());
    return value > 0 ? value : null;
  }

  bool get _isPix => _selectedMethod == 'Pix';

  bool get _requiresCard => _selectedMethod != 'Pix';

  String get _pixPayload {
    final amount = (_parsedAmount ?? 0).toStringAsFixed(2);
    return 'MEU-TRANSPORTE-PIX|RECARGA|VALOR:$amount|BENEFICIARIO:CARTAO-ESTUDANTIL';
  }

  String? get _cardBrand {
    final digits = _cardNumberController.text.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('4')) return 'Visa';
    final first2 =
        digits.length >= 2 ? int.tryParse(digits.substring(0, 2)) : null;
    if (first2 != null && first2 >= 51 && first2 <= 55) return 'Mastercard';
    final first4 =
        digits.length >= 4 ? int.tryParse(digits.substring(0, 4)) : null;
    if (first4 != null && first4 >= 2221 && first4 <= 2720) return 'Mastercard';
    return null;
  }

  void _onCardNumberChanged(String _) => setState(() => _cardError = null);

  void _clearCardError() {
    if (_cardError == null) return;
    setState(() => _cardError = null);
  }

  String? _validateCard() {
    final number = _cardNumberController.text.replaceAll(RegExp(r'\D'), '');
    final expiry = _cardExpiryController.text.trim();
    final cvv = _cardCvvController.text.trim();
    if (number.length != 16) return 'Informe os 16 dígitos do cartão.';
    final match = RegExp(r'^(\d{2})/(\d{2})$').firstMatch(expiry);
    if (match == null) return 'Informe a validade no formato MM/AA.';
    final month = int.parse(match.group(1)!);
    if (month < 1 || month > 12) return 'Mês de validade inválido.';
    if (cvv.length < 3 || cvv.length > 4) {
      return 'Informe o CVV com 3 ou 4 dígitos.';
    }
    return null;
  }

  void _selectPreset(double value) {
    setState(() {
      _amountController.text = '${value.toStringAsFixed(0)},00';
      _amountError = null;
      _submitError = null;
    });
  }

  Future<void> _submit() async {
    final amount = parseDouble(_amountController.text.trim());
    if (amount < 1 || amount > 1000) {
      setState(() {
        _amountError = 'Informe um valor entre R\$ 1,00 e R\$ 1.000,00.';
      });
      return;
    }

    if (_requiresCard) {
      final cardError = _validateCard();
      if (cardError != null) {
        setState(() => _cardError = cardError);
        return;
      }
    }

    setState(() {
      _submitting = true;
      _amountError = null;
      _cardError = null;
      _submitError = null;
    });

    final result = await widget.viewModel.recharge(
      amount: amount,
      method: _selectedMethod,
    );
    if (!mounted) return;

    result.when(
      success: (data) => Navigator.of(context).pop(data),
      failure: (error) {
        setState(() {
          _submitting = false;
          _submitError = error.message;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final currentAmount = _parsedAmount;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        YellowSpacing.lg,
        YellowSpacing.lg,
        YellowSpacing.lg,
        YellowSpacing.lg + bottomInset,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Recarregar cartão',
                          style: YellowTypography.title2),
                      const SizedBox(height: YellowSpacing.xs),
                      Text(
                        'Saldo atual: ${widget.viewModel.balanceText}',
                        style: YellowTypography.body,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Fechar',
                  onPressed:
                      _submitting ? null : () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: YellowSpacing.lg),
            const Text('Valores rápidos', style: YellowTypography.bodyBold),
            const SizedBox(height: YellowSpacing.sm),
            Wrap(
              spacing: YellowSpacing.sm,
              runSpacing: YellowSpacing.sm,
              children: [
                for (final preset in HomeViewModel.rechargePresets)
                  ChoiceChip(
                    label: Text(BrFormat.currency(preset)),
                    selected: currentAmount == preset,
                    onSelected:
                        _submitting ? null : (_) => _selectPreset(preset),
                  ),
              ],
            ),
            const SizedBox(height: YellowSpacing.md),
            YellowInput(
              label: 'Valor da recarga (R\$)',
              hint: 'Ex: 25,00',
              controller: _amountController,
              prefixIcon: Icons.attach_money_rounded,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              textInputAction: TextInputAction.done,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9,.]')),
              ],
              errorText: _amountError,
              enabled: !_submitting,
              onChanged: (_) {
                if (_amountError != null || _submitError != null) {
                  setState(() {
                    _amountError = null;
                    _submitError = null;
                  });
                } else {
                  setState(() {});
                }
              },
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: YellowSpacing.sm),
            const Text('Forma de pagamento', style: YellowTypography.bodyBold),
            const SizedBox(height: YellowSpacing.sm),
            Wrap(
              spacing: YellowSpacing.sm,
              runSpacing: YellowSpacing.sm,
              children: [
                for (final method in HomeViewModel.rechargeMethods)
                  ChoiceChip(
                    label: Text(method),
                    selected: _selectedMethod == method,
                    onSelected: _submitting
                        ? null
                        : (_) => setState(() {
                              _selectedMethod = method;
                              _cardError = null;
                            }),
                  ),
              ],
            ),
            if (_isPix) ...[
              const SizedBox(height: YellowSpacing.md),
              Container(
                padding: const EdgeInsets.all(YellowSpacing.md),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(YellowSpacing.radiusLg),
                  boxShadow: YellowShadows.xs,
                ),
                child: Column(
                  children: [
                    const Text('QR Code Pix (simulado)',
                        style: YellowTypography.bodyBold),
                    const SizedBox(height: YellowSpacing.sm),
                    if (_parsedAmount == null)
                      const Text(
                        'Informe um valor válido para gerar o QR Code.',
                        style: YellowTypography.caption,
                        textAlign: TextAlign.center,
                      )
                    else
                      QrImageView(
                        data: _pixPayload,
                        version: QrVersions.auto,
                        size: 180,
                        backgroundColor: Colors.white,
                      ),
                    const SizedBox(height: YellowSpacing.xs),
                    const Text(
                      'Aponte a câmera para pagar. Recarga simulada para testes.',
                      style: YellowTypography.caption,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ],
            if (_requiresCard) ...[
              const SizedBox(height: YellowSpacing.md),
              Row(
                children: [
                  const Text('Dados do cartão (simulados)',
                      style: YellowTypography.bodyBold),
                  if (_cardBrand != null) ...[
                    const SizedBox(width: YellowSpacing.sm),
                    CategoryBadge(
                      label: _cardBrand!,
                      tone: BadgeTone.info,
                      icon: Icons.credit_card_rounded,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: YellowSpacing.sm),
              YellowInput(
                label: 'Número do cartão',
                hint: '0000 0000 0000 0000',
                controller: _cardNumberController,
                prefixIcon: Icons.credit_card_rounded,
                keyboardType: TextInputType.number,
                inputFormatters: [_CardNumberFormatter()],
                enabled: !_submitting,
                onChanged: _onCardNumberChanged,
              ),
              YellowInput(
                label: 'Validade',
                hint: 'MM/AA',
                controller: _cardExpiryController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  _CardExpiryFormatter(),
                ],
                enabled: !_submitting,
                onChanged: (_) => _clearCardError(),
              ),
              YellowInput(
                label: 'CVV',
                hint: '123',
                controller: _cardCvvController,
                obscureText: true,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(4),
                ],
                enabled: !_submitting,
                onChanged: (_) => _clearCardError(),
              ),
            ],
            if (_cardError != null) ...[
              const SizedBox(height: YellowSpacing.md),
              CategoryBadge(
                label: _cardError!,
                tone: BadgeTone.danger,
                icon: Icons.error_outline,
              ),
            ],
            if (_submitError != null) ...[
              const SizedBox(height: YellowSpacing.md),
              CategoryBadge(
                label: _submitError!,
                tone: BadgeTone.danger,
                icon: Icons.error_outline,
              ),
            ],
            const SizedBox(height: YellowSpacing.lg),
            YellowButton(
              label: 'Confirmar recarga',
              icon: Icons.add_card_rounded,
              isLoading: _submitting,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}

class _CardExpiryFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final limited = digits.length > 4 ? digits.substring(0, 4) : digits;
    final text = limited.length > 2
        ? '${limited.substring(0, 2)}/${limited.substring(2)}'
        : limited;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final limited = digits.length > 16 ? digits.substring(0, 16) : digits;
    final buffer = StringBuffer();
    for (var i = 0; i < limited.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(limited[i]);
    }
    final text = buffer.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
