import 'package:core/core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../home_view_model.dart';

class RechargeSheet extends StatefulWidget {
  const RechargeSheet({super.key, required this.viewModel, this.initialAmount});
  final HomeViewModel viewModel;
  final double? initialAmount;

  @override
  State<RechargeSheet> createState() => RechargeSheetState();
}

class RechargeSheetState extends State<RechargeSheet> {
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
                inputFormatters: [CardNumberFormatter()],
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
                  CardExpiryFormatter(),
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

class CardExpiryFormatter extends TextInputFormatter {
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

class CardNumberFormatter extends TextInputFormatter {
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
