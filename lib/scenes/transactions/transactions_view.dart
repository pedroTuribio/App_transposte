import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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

  Future<void> _showTransactionDetail(Transaction transaction) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(YellowSpacing.radiusXl),
        ),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(YellowSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text('Detalhes da recarga',
                      style: YellowTypography.title3),
                ),
                IconButton(
                  tooltip: 'Fechar',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: YellowSpacing.md),
            Container(
              padding: const EdgeInsets.all(YellowSpacing.md),
              decoration: BoxDecoration(
                color: YellowColors.yellow100,
                borderRadius: BorderRadius.circular(YellowSpacing.radiusMd),
              ),
              child: Text(
                BrFormat.currency(transaction.amount),
                style: YellowTypography.title1,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: YellowSpacing.md),
            _DetailRow(label: 'Método', value: transaction.description),
            _DetailRow(label: 'Data', value: vm.formatDate(transaction)),
            _DetailRow(label: 'ID', value: '#${transaction.id}'),
            const SizedBox(height: YellowSpacing.sm),
            const Text(
              'Comprovante simulado para demonstração.',
              style: YellowTypography.caption,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: YellowSpacing.md),
            YellowButton(
              label: 'Copiar ID',
              icon: Icons.copy_rounded,
              variant: YellowButtonVariant.outline,
              onPressed: () async {
                await Clipboard.setData(
                  ClipboardData(text: transaction.id),
                );
                if (!context.mounted) return;
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    const SnackBar(content: Text('ID da recarga copiado.')),
                  );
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
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Voltar',
          onPressed: vm.goBack,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Extrato completo'),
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
          const Text('Filtros', style: YellowTypography.title3),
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
          Text('Movimentações (${vm.resultCount})',
              style: YellowTypography.title3),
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
    return Container(
      padding: const EdgeInsets.all(YellowSpacing.md),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(YellowSpacing.radiusLg),
        boxShadow: YellowShadows.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CategoryBadge(
            label: '$count movimenta${count == 1 ? 'ção' : 'ções'} no filtro',
            tone: BadgeTone.info,
            icon: Icons.receipt_long_rounded,
          ),
          const SizedBox(height: YellowSpacing.md),
          Row(
            children: [
              Expanded(
                child: _SummaryValue(
                  label: 'Entradas',
                  value: viewModel.totalInText,
                  color: YellowColors.success,
                ),
              ),
              const SizedBox(width: YellowSpacing.md),
              Expanded(
                child: _SummaryValue(
                  label: 'Saídas',
                  value: viewModel.totalOutText,
                  color: YellowColors.error,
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
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: YellowTypography.caption),
        const SizedBox(height: YellowSpacing.xxs),
        Text(value,
            style: YellowTypography.bodyBold.copyWith(color: color)),
      ],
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
                textAlign: TextAlign.center,
                style: YellowTypography.bodyLarge),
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
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: YellowSpacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: YellowTypography.caption),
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
