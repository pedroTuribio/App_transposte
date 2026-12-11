import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../app/app_navigation_bar.dart';
import '../../app/app_navigator.dart';
import '../../app/app_surface.dart';
import '../../app/receipt_share.dart';
import 'home_skeleton.dart';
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
      builder: (context) => _RechargeSheet(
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
            HomeStatus.loading => const HomeSkeleton(),
            HomeStatus.error => _ErrorState(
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
          _HomeHeader(
            greetingName: vm.greetingName,
            updatedLabel: vm.lastUpdatedAt != null ? _lastUpdatedLabel : null,
            onProfile: vm.onProfileTap,
          ),
          if (vm.refreshError != null) ...[
            const SizedBox(height: YellowSpacing.md),
            _RefreshErrorBanner(
              message: vm.refreshError!,
              offline: vm.isOffline,
              onRetry: _refresh,
            ),
          ],
          const SizedBox(height: YellowSpacing.lg),
          _HomeBalanceCard(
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
                child: _Shortcut(
                  icon: Icons.refresh_rounded,
                  label: 'Atualizar',
                  hint: 'Sincronizar',
                  onTap: _refresh,
                ),
              ),
              const SizedBox(width: YellowSpacing.sm),
              Expanded(
                child: _Shortcut(
                  icon: Icons.add_card_rounded,
                  label: 'Recarga',
                  hint: 'Pix ou cartão',
                  onTap: () => _openRechargeSheet(),
                ),
              ),
              const SizedBox(width: YellowSpacing.sm),
              Expanded(
                child: _Shortcut(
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
            _LowBalanceBanner(
              message: vm.lowBalanceMessage,
              onRecharge: () =>
                  _openRechargeSheet(initialAmount: vm.suggestedRecharge),
            ),
            const SizedBox(height: YellowSpacing.lg),
          ],
          _BalancePlannerCard(
            viewModel: vm,
            onRecharge: vm.shouldSuggestRecharge
                ? () => _openRechargeSheet(initialAmount: vm.suggestedRecharge)
                : null,
          ),
          const SizedBox(height: YellowSpacing.md),
          _StatementEntry(onTap: vm.onStatementTap),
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

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.greetingName,
    required this.updatedLabel,
    required this.onProfile,
  });

  final String greetingName;
  final String? updatedLabel;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final initial = greetingName.trim().isEmpty
        ? 'E'
        : greetingName.trim()[0].toUpperCase();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'CARTÃO ESTUDANTIL',
                style: YellowTypography.caption.copyWith(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? YellowColors.yellow500
                      : YellowColors.orange600,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: YellowSpacing.xs),
              Text(
                'Olá, $greetingName',
                style: YellowTypography.title1,
              ),
              const SizedBox(height: YellowSpacing.xxs),
              Text(
                'Confira o saldo e o histórico do seu cartão.',
                style: YellowTypography.body.copyWith(
                  color: scheme.onSurface.withValues(alpha: 0.68),
                ),
              ),
              if (updatedLabel != null) ...[
                const SizedBox(height: YellowSpacing.xs),
                Row(
                  children: [
                    Icon(
                      Icons.schedule_rounded,
                      size: 13,
                      color: scheme.onSurface.withValues(alpha: 0.48),
                    ),
                    const SizedBox(width: YellowSpacing.xs),
                    Text(
                      updatedLabel!,
                      style: YellowTypography.caption.copyWith(
                        color: scheme.onSurface.withValues(alpha: 0.55),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: YellowSpacing.md),
        Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onProfile,
            child: Container(
              width: 50,
              height: 50,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: YellowColors.yellow500,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? YellowColors.darkOutline
                      : YellowColors.neutral0,
                  width: 2,
                ),
                boxShadow: YellowShadows.sm,
              ),
              child: Text(
                initial,
                style: YellowTypography.title3.copyWith(
                  color: YellowColors.blue900,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HomeBalanceCard extends StatelessWidget {
  const _HomeBalanceCard({
    required this.balanceText,
    required this.holderName,
    required this.cardNumber,
    required this.statusLabel,
    required this.cardTypeLabel,
    required this.isActive,
  });

  final String balanceText;
  final String holderName;
  final String cardNumber;
  final String statusLabel;
  final String cardTypeLabel;
  final bool isActive;

  String get _maskedCardNumber {
    final digits = cardNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return '••••';
    final last4 =
        digits.length >= 4 ? digits.substring(digits.length - 4) : digits;
    return '•••• $last4';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [YellowColors.blue900, YellowColors.blue700],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(YellowSpacing.radiusXl),
        boxShadow: YellowShadows.lg,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(YellowSpacing.radiusXl),
        child: Stack(
          children: [
            Positioned(
              right: -46,
              top: -58,
              child: Container(
                width: 190,
                height: 190,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: YellowColors.yellow500.withValues(alpha: 0.16),
                ),
              ),
            ),
            Positioned(
              right: 34,
              top: 24,
              child: Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: YellowColors.orange500.withValues(alpha: 0.14),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(YellowSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: YellowColors.yellow500,
                          borderRadius:
                              BorderRadius.circular(YellowSpacing.radiusMd),
                        ),
                        child: const Icon(
                          Icons.directions_bus_rounded,
                          color: YellowColors.blue900,
                          size: 21,
                        ),
                      ),
                      const SizedBox(width: YellowSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Cartão $cardTypeLabel',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: YellowTypography.bodyBold.copyWith(
                                color: YellowColors.neutral0,
                              ),
                            ),
                            Text(
                              'Mobilidade estudantil',
                              style: YellowTypography.caption.copyWith(
                                color: YellowColors.neutral0
                                    .withValues(alpha: 0.58),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: YellowSpacing.sm),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: YellowSpacing.sm + 2,
                          vertical: YellowSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: YellowColors.neutral0.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(
                            YellowSpacing.radiusPill,
                          ),
                          border: Border.all(
                            color:
                                YellowColors.neutral0.withValues(alpha: 0.18),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: isActive
                                    ? YellowColors.yellow500
                                    : YellowColors.orange500,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: YellowSpacing.xs + 1),
                            Text(
                              statusLabel,
                              style: YellowTypography.caption.copyWith(
                                color: YellowColors.neutral0,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: YellowSpacing.xl),
                  Text(
                    'Saldo disponível',
                    style: YellowTypography.caption.copyWith(
                      color: YellowColors.neutral0.withValues(alpha: 0.68),
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: YellowSpacing.xs),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      balanceText,
                      style: YellowTypography.display.copyWith(
                        color: YellowColors.neutral0,
                        letterSpacing: -0.8,
                      ),
                    ),
                  ),
                  const SizedBox(height: YellowSpacing.lg),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'TITULAR',
                              style: YellowTypography.caption.copyWith(
                                color: YellowColors.neutral0
                                    .withValues(alpha: 0.45),
                                fontSize: 10,
                                letterSpacing: 1,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: YellowSpacing.xxs),
                            Text(
                              holderName.isEmpty ? 'Estudante' : holderName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: YellowTypography.bodyBold.copyWith(
                                color: YellowColors.neutral0,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: YellowSpacing.md),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'CARTÃO',
                            style: YellowTypography.caption.copyWith(
                              color:
                                  YellowColors.neutral0.withValues(alpha: 0.45),
                              fontSize: 10,
                              letterSpacing: 1,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: YellowSpacing.xxs),
                          Text(
                            _maskedCardNumber,
                            style: YellowTypography.bodyBold.copyWith(
                              color: YellowColors.neutral0,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({
    required this.icon,
    required this.label,
    required this.hint,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AppSurface(
      onTap: onTap,
      shadow: false,
      padding: const EdgeInsets.symmetric(
        horizontal: YellowSpacing.sm + 2,
        vertical: YellowSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppIconTile(icon: icon, size: 38, radius: YellowSpacing.radiusSm),
              const Spacer(),
              Icon(
                Icons.arrow_outward_rounded,
                size: 14,
                color: scheme.onSurface.withValues(alpha: 0.32),
              ),
            ],
          ),
          const SizedBox(height: YellowSpacing.sm + 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: YellowTypography.bodyBold,
          ),
          const SizedBox(height: 1),
          Text(
            hint,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: YellowTypography.caption.copyWith(
              color: scheme.onSurface.withValues(alpha: 0.52),
            ),
          ),
        ],
      ),
    );
  }
}

class _LowBalanceBanner extends StatelessWidget {
  const _LowBalanceBanner({required this.message, required this.onRecharge});

  final String message;
  final VoidCallback onRecharge;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(YellowSpacing.md),
      decoration: BoxDecoration(
        color: YellowColors.error.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(YellowSpacing.radiusLg),
        border: Border.all(color: YellowColors.error.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.warning_amber_rounded,
                  color: YellowColors.error),
              const SizedBox(width: YellowSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Saldo baixo',
                      style: YellowTypography.bodyBold
                          .copyWith(color: YellowColors.error),
                    ),
                    const SizedBox(height: YellowSpacing.xxs),
                    Text(
                      message,
                      style: YellowTypography.caption.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: YellowSpacing.sm),
          YellowButton(
            label: 'Recarregar agora',
            icon: Icons.add_card_rounded,
            onPressed: onRecharge,
          ),
        ],
      ),
    );
  }
}

class _BalancePlannerCard extends StatelessWidget {
  const _BalancePlannerCard({required this.viewModel, this.onRecharge});

  final HomeViewModel viewModel;
  final VoidCallback? onRecharge;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final highlight = isDark ? YellowColors.blue900 : YellowColors.blue100;
    final headlineColor = isDark ? YellowColors.neutral0 : YellowColors.blue900;
    final subtitleColor =
        isDark ? YellowColors.neutral300 : YellowColors.blue700;

    return AppSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const AppIconTile(icon: Icons.insights_rounded),
              const SizedBox(width: YellowSpacing.md),
              const Expanded(
                child: Text('Planejador de saldo',
                    style: YellowTypography.bodyBold),
              ),
              if (viewModel.isLowBalance)
                const CategoryBadge(
                  label: 'Saldo baixo',
                  tone: BadgeTone.danger,
                )
              else
                const CategoryBadge(
                  label: 'Estimativa',
                  tone: BadgeTone.info,
                ),
            ],
          ),
          const SizedBox(height: YellowSpacing.md),
          Container(
            padding: const EdgeInsets.all(YellowSpacing.md),
            decoration: BoxDecoration(
              color: highlight,
              borderRadius: BorderRadius.circular(YellowSpacing.radiusLg),
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: const BoxDecoration(
                    color: YellowColors.yellow500,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.route_rounded,
                    color: YellowColors.blue900,
                    size: 21,
                  ),
                ),
                const SizedBox(width: YellowSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        viewModel.plannerHeadline,
                        style: YellowTypography.title2.copyWith(
                          color: headlineColor,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: YellowSpacing.xxs),
                      Text(
                        viewModel.plannerSubtitle,
                        style: YellowTypography.body.copyWith(
                          color: subtitleColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: YellowSpacing.sm),
          Text(
            'Baseado nas passagens dos últimos 30 dias.',
            style: YellowTypography.caption.copyWith(
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.55),
            ),
          ),
          if (onRecharge != null) ...[
            const SizedBox(height: YellowSpacing.md),
            YellowButton(
              label:
                  'Recarregar ${BrFormat.currency(viewModel.suggestedRecharge)}',
              icon: Icons.add_card_rounded,
              onPressed: onRecharge,
            ),
          ],
        ],
      ),
    );
  }
}

class _StatementEntry extends StatelessWidget {
  const _StatementEntry({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppSurface(
      onTap: onTap,
      padding: const EdgeInsets.all(YellowSpacing.md),
      shadow: false,
      child: Row(
        children: [
          const AppIconTile(icon: Icons.receipt_long_rounded),
          const SizedBox(width: YellowSpacing.md),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Ver extrato completo', style: YellowTypography.bodyBold),
                SizedBox(height: 1),
                Text('Filtros por período e tipo',
                    style: YellowTypography.caption),
              ],
            ),
          ),
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color:
                  isDark ? YellowColors.darkOutline : YellowColors.neutral100,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.chevron_right_rounded, size: 19),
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

class _ErrorState extends StatelessWidget {
  const _ErrorState({
    required this.message,
    required this.onRetry,
    this.offline = false,
  });

  final String message;
  final VoidCallback onRetry;
  final bool offline;

  @override
  Widget build(BuildContext context) {
    final title =
        offline ? 'Você está sem conexão' : 'Não foi possível carregar';
    final description =
        offline ? 'Verifique sua internet e tente novamente.' : message;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(YellowSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: YellowColors.error.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              child: Icon(
                offline ? Icons.wifi_off_rounded : Icons.cloud_off_rounded,
                size: 34,
                color: YellowColors.error,
              ),
            ),
            const SizedBox(height: YellowSpacing.md),
            Text(
              title,
              textAlign: TextAlign.center,
              style: YellowTypography.title3,
            ),
            const SizedBox(height: YellowSpacing.xs),
            Text(
              description,
              textAlign: TextAlign.center,
              style: YellowTypography.body,
            ),
            if (offline) ...[
              const SizedBox(height: YellowSpacing.xs),
              Text(
                message,
                textAlign: TextAlign.center,
                style: YellowTypography.caption,
              ),
            ],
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

class _RefreshErrorBanner extends StatelessWidget {
  const _RefreshErrorBanner({
    required this.message,
    required this.offline,
    required this.onRetry,
  });

  final String message;
  final bool offline;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(YellowSpacing.md),
      decoration: BoxDecoration(
        color: YellowColors.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(YellowSpacing.radiusLg),
        border: Border.all(color: YellowColors.error.withValues(alpha: 0.28)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            offline ? Icons.wifi_off_rounded : Icons.sync_problem_rounded,
            color: YellowColors.error,
          ),
          const SizedBox(width: YellowSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  offline
                      ? 'Sem conexão. Exibindo dados anteriores.'
                      : 'Não foi possível atualizar.',
                  style: YellowTypography.bodyBold
                      .copyWith(color: YellowColors.error),
                ),
                const SizedBox(height: YellowSpacing.xxs),
                Text(message, style: YellowTypography.caption),
              ],
            ),
          ),
          const SizedBox(width: YellowSpacing.sm),
          TextButton(
            onPressed: onRetry,
            child: const Text('Tentar novamente'),
          ),
        ],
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
  const _RechargeSheet({required this.viewModel, this.initialAmount});
  final HomeViewModel viewModel;
  final double? initialAmount;

  @override
  State<_RechargeSheet> createState() => _RechargeSheetState();
}

class _RechargeSheetState extends State<_RechargeSheet> {
  late final TextEditingController _amountController;
  final _cardNumberController = TextEditingController();
  final _cardExpiryController = TextEditingController();
  final _cardCvvController = TextEditingController();
  String _selectedMethod = HomeViewModel.rechargeMethods.first;
  String? _amountError;
  String? _cardError;
  String? _submitError;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialAmount;
    _amountController = TextEditingController(
      text: initial != null
          ? initial.toStringAsFixed(2).replaceAll('.', ',')
          : '20,00',
    );
  }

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
