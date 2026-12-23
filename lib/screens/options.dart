import 'package:flutter/material.dart';

import '../palette.dart';
import '../state.dart';
import '../widgets.dart';
import 'payment.dart';

class OptionsScreen extends StatelessWidget {
  const OptionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return AppPage(
      title: s.isPass ? 'Travel pass' : 'Your ticket',
      subtitle: '${stations[s.from]} to ${stations[s.to]}, '
          '${s.stops} ${s.stops == 1 ? 'stop' : 'stops'}',
      children: [
        const SectionTitle('Train'),
        Choices(
          options: const ['Standard', 'Air-conditioned'],
          selected: s.train,
          onSelected: (v) => s.update(() => s.train = v),
        ),
        if (s.isPass) ...[
          const SectionTitle('Pass length'),
          Choices(
            options: const ['Monthly', 'Quarterly'],
            selected: s.passLength,
            onSelected: (v) => s.update(() => s.passLength = v),
          ),
        ] else ...[
          const SectionTitle('Trip'),
          Choices(
            options: const ['One way', 'Return'],
            selected: s.trip,
            onSelected: (v) => s.update(() => s.trip = v),
          ),
          const SectionTitle('Passengers'),
          ListRow(
            title: 'Adult',
            subtitle: '13 and over',
            trailing: _Stepper(
              value: s.adults,
              onChanged: (v) => s.update(() => s.adults = v),
            ),
          ),
          ListRow(
            title: 'Child',
            subtitle: '5 to 12, half fare',
            trailing: _Stepper(
              value: s.children,
              onChanged: (v) => s.update(() => s.children = v),
            ),
          ),
        ],
        const SectionTitle('Class'),
        Choices(
          options: const ['Second', 'First'],
          selected: s.travelClass,
          onSelected: (v) => s.update(() => s.travelClass = v),
        ),
        if (!s.isPass)
          ListRow(
            title: 'Concession',
            subtitle: 'Half fare for eligible riders',
            trailing: SelectDot(s.concession),
            onTap: () => s.update(() => s.concession = !s.concession),
          ),
        const SizedBox(height: 20),
        FareBar(
          title: 'Total fare',
          note: 'Sample price',
          amount: rupees(s.fare),
        ),
        Gutter(
          top: 18,
          child: PrimaryButton(
            'Go to payment',
            onPressed: s.fare == 0
                ? null
                : () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const PaymentScreen(),
                      ),
                    ),
          ),
        ),
      ],
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final style = IconButton.styleFrom(
      backgroundColor: Palette.of(context).soft,
      fixedSize: const Size(44, 44),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Fewer',
          style: style,
          onPressed: value > 0 ? () => onChanged(value - 1) : null,
          icon: const Icon(Icons.remove),
        ),
        SizedBox(
          width: 36,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
        ),
        IconButton(
          tooltip: 'More',
          style: style,
          onPressed: value < 6 ? () => onChanged(value + 1) : null,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}
