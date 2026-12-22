import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/app_surface.dart';
import '../../app/receipt_share.dart';
import 'transactions_view_model.dart';
import 'widgets/transaction_widgets.dart';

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
              const TransactionSheetHandle(),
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
              TransactionAmountHero(amount: transaction.amount),
              const SizedBox(height: YellowSpacing.lg),
              Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(YellowSpacing.radiusLg),
                  border: Border.all(color: dividerColor),
                ),
                child: Column(
                  children: [
                    TransactionDetailRow(
                      icon: Icons.payments_outlined,
                      label: 'Método',
                      value: method,
                    ),
                    Divider(height: 1, thickness: 1, color: dividerColor),
                    TransactionDetailRow(
                      icon: Icons.calendar_today_outlined,
                      label: 'Data',
                      value: vm.formatDate(transaction),
                    ),
                    Divider(height: 1, thickness: 1, color: dividerColor),
                    TransactionDetailRow(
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
            TransactionsStatus.error => TransactionsErrorState(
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
          TransactionSummaryCard(viewModel: vm),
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
            TransactionsEmptyState(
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
                TransactionListTile(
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
