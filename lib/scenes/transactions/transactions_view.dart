import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/app_surface.dart';
import '../../app/receipt_share.dart';
import 'transactions_view_model.dart';

class TransactionsView extends StatefulWidget {
  const TransactionsView({super.key, required this.viewModel});
  final TransactionsViewModel viewModel;

  @override
  State<TransactionsView> createState() => _TransactionsViewState();
}

class _TransactionsViewState extends State<TransactionsView> {
  TransactionsViewModel get vm => widget.viewModel;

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

  Future<void> _copyId(BuildContext context, String id) async {
    await Clipboard.setData(ClipboardData(text: id));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('ID da recarga copiado.')),
      );
  }

  Future<void> _shareReceipt(
    BuildContext context,
    Transaction transaction,
  ) async {
    final copied = await shareOrCopy(
      receiptShareText(transaction: transaction),
      subject: 'Comprovante de recarga - Meu Transporte',
      title: 'Comprovante de recarga',
    );
    if (!copied || !context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Comprovante copiado para compartilhar.')),
      );
  }

  Future<void> _exportCsv(BuildContext context) async {
    final copied = await shareOrCopy(
      transactionsCsv(vm.visibleTransactions),
      subject: 'Extrato - Meu Transporte',
      title: 'Extrato em CSV',
    );
    if (!copied || !context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Extrato CSV copiado para compartilhar.')),
      );
  }

  Future<void> _showTransactionDetail(Transaction transaction) async {
    final method = transaction.description.replaceFirst('Recarga ', '');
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
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final dividerColor =
            isDark ? YellowColors.darkOutline : YellowColors.neutral200;
        final noteColor =
            isDark ? YellowColors.neutral300 : YellowColors.neutral500;
        return SingleChildScrollView(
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
                    tooltip: 'Compartilhar comprovante',
                    onPressed: () => _shareReceipt(context, transaction),
                    icon: const Icon(Icons.share_rounded),
                  ),
                  IconButton(
                    tooltip: 'Fechar',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: YellowSpacing.sm),
              _AmountHero(amount: transaction.amount),
              const SizedBox(height: YellowSpacing.lg),
              Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(YellowSpacing.radiusLg),
                  border: Border.all(color: dividerColor),
                ),
                child: Column(
                  children: [
                    _DetailRow(
                      icon: Icons.payments_outlined,
                      label: 'Método',
                      value: method,
                    ),
                    Divider(height: 1, thickness: 1, color: dividerColor),
                    _DetailRow(
                      icon: Icons.calendar_today_outlined,
                      label: 'Data',
                      value: vm.formatDate(transaction),
                    ),
                    Divider(height: 1, thickness: 1, color: dividerColor),
                    _DetailRow(
                      icon: Icons.confirmation_number_outlined,
                      label: 'ID da transação',
                      value: '#${transaction.id}',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: YellowSpacing.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded, size: 15, color: noteColor),
                  const SizedBox(width: YellowSpacing.sm),
                  Expanded(
                    child: Text(
                      'Comprovante simulado para demonstração.',
                      style:
                          YellowTypography.caption.copyWith(color: noteColor),
                    ),
                  ),
                ],
              ),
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
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Voltar',
          onPressed: vm.goBack,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Extrato completo'),
        actions: [
          IconButton(
            tooltip: 'Exportar CSV',
            onPressed: () {
              if (vm.status == TransactionsStatus.ready) _exportCsv(context);
            },
            icon: const Icon(Icons.ios_share_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: vm,
          builder: (context, _) => switch (vm.status) {
            TransactionsStatus.loading =>
              const Center(child: CircularProgressIndicator()),
            TransactionsStatus.error => _ErrorState(
                message: vm.errorMessage ?? 'Erro ao carregar o extrato.',
                onRetry: vm.load,
              ),
            TransactionsStatus.ready => _buildContent(context),
          },
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final groups = vm.grouped;
    return RefreshIndicator(
      onRefresh: vm.refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(YellowSpacing.lg),
        children: [
          _SummaryCard(viewModel: vm),
          const SizedBox(height: YellowSpacing.lg),
          const AppSectionHeader(
            title: 'Filtros',
            subtitle: 'Refine por período e tipo',
          ),
          const SizedBox(height: YellowSpacing.sm),
          Wrap(
            spacing: YellowSpacing.sm,
            children: [
              for (final filter in TransactionsViewModel.typeFilters)
                ChoiceChip(
                  label: Text(filter),
                  selected: vm.typeFilter == filter,
                  onSelected: (_) => vm.selectType(filter),
                ),
            ],
          ),
          const SizedBox(height: YellowSpacing.sm),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('Todos os meses'),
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
          if (vm.hasFilters) ...[
            const SizedBox(height: YellowSpacing.sm),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: vm.clearFilters,
                icon: const Icon(Icons.close_rounded, size: 18),
                label: const Text('Limpar filtros'),
              ),
            ),
          ],
          const SizedBox(height: YellowSpacing.lg),
          AppSectionHeader(
            title: 'Movimentações (${vm.resultCount})',
            subtitle: 'Toque em uma recarga para ver o comprovante',
          ),
          const SizedBox(height: YellowSpacing.sm),
          if (groups.isEmpty)
            _EmptyState(
              hasFilters: vm.hasFilters,
              onClear: vm.clearFilters,
            )
          else
            for (final entry in groups.entries) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: YellowSpacing.sm),
                child: Text(entry.key, style: YellowTypography.bodyBold),
              ),
              for (final transaction in entry.value)
                _TransactionTile(
                  transaction: transaction,
                  amountText: vm.formatAmount(transaction),
                  dateText: vm.formatDate(transaction),
                  onTap: transaction.isRecharge
                      ? () => _showTransactionDetail(transaction)
                      : null,
                ),
              const SizedBox(height: YellowSpacing.sm),
            ],
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.viewModel});
  final TransactionsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final count = viewModel.resultCount;
    return AppSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const AppIconTile(icon: Icons.receipt_long_rounded),
              const SizedBox(width: YellowSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Resumo do período',
                        style: YellowTypography.bodyBold),
                    const SizedBox(height: 1),
                    Text(
                      '$count movimenta${count == 1 ? 'ção' : 'ções'} no filtro',
                      style: YellowTypography.caption,
                    ),
                  ],
                ),
              ),
              CategoryBadge(
                label: '$count',
                tone: BadgeTone.info,
              ),
            ],
          ),
          const SizedBox(height: YellowSpacing.md),
          Row(
            children: [
              Expanded(
                child: _SummaryValue(
                  label: 'Entradas',
                  value: viewModel.totalInText,
                  color: YellowColors.success,
                  icon: Icons.south_west_rounded,
                  tint: YellowColors.success,
                ),
              ),
              const SizedBox(width: YellowSpacing.sm),
              Expanded(
                child: _SummaryValue(
                  label: 'Saídas',
                  value: viewModel.totalOutText,
                  color: YellowColors.error,
                  icon: Icons.north_east_rounded,
                  tint: YellowColors.error,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryValue extends StatelessWidget {
  const _SummaryValue({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
    required this.tint,
  });

  final String label;
  final String value;
  final Color color;
  final IconData icon;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(YellowSpacing.sm + YellowSpacing.xs),
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(YellowSpacing.radiusMd),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: tint.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 17, color: color),
          ),
          const SizedBox(width: YellowSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: YellowTypography.caption),
                const SizedBox(height: 1),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: YellowTypography.bodyBold.copyWith(color: color),
                  ),
                ),
              ],
            ),
          ),
        ],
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
    return AppSurface(
      margin: const EdgeInsets.only(bottom: YellowSpacing.sm),
      onTap: onTap,
      shadow: false,
      padding: const EdgeInsets.all(YellowSpacing.sm + YellowSpacing.xs),
      child: Row(
        children: [
          AppIconTile(
            icon: isRecharge
                ? Icons.arrow_downward_rounded
                : Icons.directions_bus_rounded,
            size: 42,
            radius: YellowSpacing.radiusMd,
            background: color.withValues(alpha: 0.12),
            foreground: color,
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
                const SizedBox(height: 1),
                Text(dateText, style: YellowTypography.caption),
              ],
            ),
          ),
          const SizedBox(width: YellowSpacing.sm),
          Text(amountText,
              style: YellowTypography.bodyBold.copyWith(color: color)),
          if (onTap != null) ...[
            const SizedBox(width: YellowSpacing.xs),
            Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.35),
            ),
          ],
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.hasFilters, required this.onClear});

  final bool hasFilters;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: YellowSpacing.xl),
      child: Column(
        children: [
          const Icon(Icons.search_off_rounded, size: 48),
          const SizedBox(height: YellowSpacing.sm),
          const Text(
            'Nenhuma movimentação com esses filtros.',
            style: YellowTypography.body,
          ),
          if (hasFilters) ...[
            const SizedBox(height: YellowSpacing.md),
            TextButton(
              onPressed: onClear,
              child: const Text('Limpar filtros'),
            ),
          ],
        ],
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

class _DetailRow extends StatelessWidget {
  const _DetailRow({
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
