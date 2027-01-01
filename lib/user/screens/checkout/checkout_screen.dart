import 'package:flutter/material.dart';

import '../../cart/cart_state.dart';
import '../../l10n/app_strings.dart';

enum _PaymentMethod { visa, cashOnDelivery }

extension on _PaymentMethod {
  String get label => switch (this) {
    _PaymentMethod.visa => 'Visa',
    _PaymentMethod.cashOnDelivery => 'Cash on delivery',
  };
}

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key, required this.cartState});

  final CartState cartState;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _locationController = TextEditingController();
  final _cardholderController = TextEditingController();
  final _cardNumberController = TextEditingController();
  final _expiryController = TextEditingController();
  final _securityCodeController = TextEditingController();
  _PaymentMethod _paymentMethod = _PaymentMethod.cashOnDelivery;

  @override
  void dispose() {
    _locationController.dispose();
    _cardholderController.dispose();
    _cardNumberController.dispose();
    _expiryController.dispose();
    _securityCodeController.dispose();
    super.dispose();
  }

  String? _required(String? value, String requiredMessage) {
    return value == null || value.trim().isEmpty ? requiredMessage : null;
  }

  void _confirmOrder() {
    final strings = AppStrings.of(context);
    if (!_formKey.currentState!.validate()) return;

    widget.cartState.submitOrder(
      location: _locationController.text.trim(),
      paymentMethod: _paymentMethod.label,
    );

    Navigator.of(context).popUntil((route) => route.isFirst);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(strings.text('Order submitted for processing.'))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final requiredMessage = strings.text('Required');
    final cart = widget.cartState;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          strings.text('Check Out'),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: AnimatedBuilder(
        animation: cart,
        builder: (context, _) => Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                strings.text('Delivery location'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _locationController,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  hintText: strings.text('Enter your delivery address'),
                  prefixIcon: const Icon(Icons.location_on_outlined),
                  border: const OutlineInputBorder(),
                ),
                validator: (value) => _required(value, requiredMessage),
              ),
              const SizedBox(height: 24),
              Text(
                strings.text('Payment method'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              SegmentedButton<_PaymentMethod>(
                segments: [
                  ButtonSegment(
                    value: _PaymentMethod.visa,
                    label: const Text('Visa'),
                    icon: const Icon(Icons.credit_card),
                  ),
                  ButtonSegment(
                    value: _PaymentMethod.cashOnDelivery,
                    label: Text(strings.text('Cash on delivery')),
                    icon: const Icon(Icons.payments_outlined),
                  ),
                ],
                selected: {_paymentMethod},
                onSelectionChanged: (selection) {
                  setState(() => _paymentMethod = selection.first);
                },
              ),
              if (_paymentMethod == _PaymentMethod.visa) ...[
                const SizedBox(height: 16),
                TextFormField(
                  controller: _cardholderController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: strings.text('Cardholder name'),
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) => _required(value, requiredMessage),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _cardNumberController,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: strings.text('Card number'),
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (_required(value, requiredMessage) != null) {
                      return requiredMessage;
                    }
                    final digits = value!.replaceAll(RegExp(r'\s+'), '');
                    return RegExp(r'^\d{12,19}$').hasMatch(digits)
                        ? null
                        : strings.text('Enter a valid card number');
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _expiryController,
                        keyboardType: TextInputType.datetime,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: strings.text('Expiry (MM/YY)'),
                          border: const OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (_required(value, requiredMessage) != null) {
                            return requiredMessage;
                          }
                          return RegExp(r'^(0[1-9]|1[0-2])\/\d{2}$')
                                  .hasMatch(value!.trim())
                              ? null
                              : strings.text('Use MM/YY format');
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _securityCodeController,
                        keyboardType: TextInputType.number,
                        obscureText: true,
                        decoration: InputDecoration(
                          labelText: strings.text('Security code'),
                          border: const OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (_required(value, requiredMessage) != null) {
                            return requiredMessage;
                          }
                          return RegExp(r'^\d{3,4}$').hasMatch(value!.trim())
                              ? null
                              : strings.text('Enter a valid security code');
                        },
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              Text(
                strings.text(
                  'Demo only: payment is not processed, and card details are not saved.',
                ),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: FilledButton(
          onPressed: _confirmOrder,
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
          ),
          child: Text(
            strings.text('Confirm Order'),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }
}
