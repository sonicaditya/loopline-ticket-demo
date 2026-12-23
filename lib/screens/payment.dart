import 'package:flutter/material.dart';

import '../palette.dart';
import '../state.dart';
import '../widgets.dart';
import 'ticket.dart';

class PaymentScreen extends StatelessWidget {
  const PaymentScreen({super.key});

  void _pay(BuildContext context, AppState state) {
    final navigator = Navigator.of(context);
    final ticket = state.buy(DateTime.now());
    navigator.pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => TicketScreen(ticket: ticket)),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final methods = {
      wallet: 'Balance ${rupees(s.balance)}',
      'Bank app': 'Approve in your bank app',
      'Saved card': 'Sample card',
    };
    return AppPage(
      title: 'Payment',
      subtitle: '${stations[s.from]} to ${stations[s.to]}',
      children: [
        FareBar(
          title: 'To pay',
          note: s.payment == wallet
              ? '3% wallet discount applied'
              : 'Save 3% with the wallet',
          amount: rupees(s.due),
        ),
        const SectionTitle('Pay with'),
        for (final m in methods.entries)
          ListRow(
            title: m.key,
            subtitle: m.value,
            trailing: SelectDot(s.payment == m.key),
            onTap: () => s.update(() => s.payment = m.key),
          ),
        if (s.needsTopUp)
          const Gutter(
            top: 16,
            child: Text('Not enough balance for this fare.'),
          ),
        Gutter(
          top: 18,
          child: s.needsTopUp
              ? PrimaryButton(
                  'Add ₹500 to wallet',
                  onPressed: () => s.update(() => s.balance += 500),
                )
              : PrimaryButton(
                  s.payment == null
                      ? 'Choose how to pay'
                      : 'Pay ${rupees(s.due)}',
                  onPressed: s.payment == null ? null : () => _pay(context, s),
                ),
        ),
        Gutter(
          top: 14,
          child: Text(
            'Simulated payment. No money moves.',
            style: TextStyle(fontSize: 14, color: Palette.of(context).muted),
          ),
        ),
      ],
    );
  }
}
