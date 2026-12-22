import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/app_navigation_bar.dart';
import '../../app/app_navigator.dart';
import '../../app/app_surface.dart';
import '../../app/receipt_share.dart';
import 'home_skeleton.dart';
import 'home_view_model.dart';
import 'widgets/home_cards.dart';
import 'widgets/home_states.dart';
import 'widgets/receipt_widgets.dart';
import 'widgets/recharge_sheet.dart';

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

  Future<void> _openRechargeSheet({double? initialAmount}) async {
    final result = await showModalBottomSheet<RechargeResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(YellowSpacing.radiusXl),
        ),
      ),
      builder: (context) => RechargeSheet(
        viewModel: vm,
        initialAmount: initialAmount,
      ),
    );
    if (!mounted || result == null) return;
    await _showReceipt(result);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Recarga de ${BrFormat.currency(result.transaction.amount)} '
            'confirmada.',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Future<void> _refresh() async {
    await vm.refresh();
    if (!mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    if (vm.refreshError != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              vm.isOffline
                  ? 'Sem conexão. Exibindo os últimos dados salvos.'
                  : 'Não foi possível atualizar agora.',
            ),
            action: SnackBarAction(
              label: 'Tentar novamente',
              onPressed: _refresh,
            ),
          ),
        );
      return;
    }

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Saldos atualizados.'),
          duration: Duration(seconds: 2),
        ),
      );
  }

  String get _lastUpdatedLabel {
    final value = vm.lastUpdatedAt;
    if (value == null) return '';
    final hour = value.hour.toString().padLeft(2, '0');
    final minute = value.minute.toString().padLeft(2, '0');
    return 'Atualizado às $hour:$minute';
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
    Transaction transaction, {
    double? balanceAfter,
  }) async {
    final copied = await shareOrCopy(
      receiptShareText(
        transaction: transaction,
        balanceAfter: balanceAfter,
      ),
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
                      tooltip: 'Compartilhar comprovante',
                      onPressed: () => _shareReceipt(
                        context,
                        result.transaction,
                        balanceAfter: result.balance.amount,
                      ),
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
                ReceiptContent(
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
            const SheetHandle(),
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
            ReceiptContent(transaction: transaction),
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
            HomeStatus.loading => const HomeSkeleton(),
            HomeStatus.error => HomeErrorState(
                message: vm.errorMessage ?? 'Erro ao carregar.',
                offline: vm.isOffline,
                onRetry: vm.load,
              ),
            HomeStatus.ready => _buildContent(context),
          },
        ),
      ),
      bottomNavigationBar: AppNavigationBar(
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
      onRefresh: _refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          YellowSpacing.lg,
          YellowSpacing.md,
          YellowSpacing.lg,
          YellowSpacing.xl,
        ),
        children: [
          HomeHeader(
            greetingName: vm.greetingName,
            updatedLabel: vm.lastUpdatedAt != null ? _lastUpdatedLabel : null,
            onProfile: vm.onProfileTap,
          ),
          if (vm.refreshError != null) ...[
            const SizedBox(height: YellowSpacing.md),
            RefreshErrorBanner(
              message: vm.refreshError!,
              offline: vm.isOffline,
              onRetry: _refresh,
            ),
          ],
          const SizedBox(height: YellowSpacing.lg),
          HomeBalanceCard(
            balanceText: vm.balanceText,
            holderName: summary.holderName,
            cardNumber: summary.cardNumber,
            statusLabel: summary.cardStatus,
            cardTypeLabel: summary.cardType,
            isActive: summary.isActive,
          ),
          const SizedBox(height: YellowSpacing.md),
          Row(
            children: [
              Expanded(
                child: HomeShortcut(
                  icon: Icons.refresh_rounded,
                  label: 'Atualizar',
                  hint: 'Sincronizar',
                  onTap: _refresh,
                ),
              ),
              const SizedBox(width: YellowSpacing.sm),
              Expanded(
                child: HomeShortcut(
                  icon: Icons.add_card_rounded,
                  label: 'Recarga',
                  hint: 'Pix ou cartão',
                  onTap: () => _openRechargeSheet(),
                ),
              ),
              const SizedBox(width: YellowSpacing.sm),
              Expanded(
                child: HomeShortcut(
                  icon: Icons.person_rounded,
                  label: 'Perfil',
                  hint: 'Sua conta',
                  onTap: vm.onProfileTap,
                ),
              ),
            ],
          ),
          const SizedBox(height: YellowSpacing.lg),
          if (vm.isLowBalance) ...[
            LowBalanceBanner(
              message: vm.lowBalanceMessage,
              onRecharge: () =>
                  _openRechargeSheet(initialAmount: vm.suggestedRecharge),
            ),
            const SizedBox(height: YellowSpacing.lg),
          ],
          BalancePlannerCard(
            viewModel: vm,
            onRecharge: vm.shouldSuggestRecharge
                ? () => _openRechargeSheet(initialAmount: vm.suggestedRecharge)
                : null,
          ),
          const SizedBox(height: YellowSpacing.md),
          StatementEntry(onTap: vm.onStatementTap),
          const SizedBox(height: YellowSpacing.lg),
          const AppSectionHeader(
            title: 'Histórico',
            subtitle: 'Últimas movimentações do cartão',
          ),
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
              TransactionTile(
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
