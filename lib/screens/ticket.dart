import 'dart:async';

import 'package:flutter/material.dart';

import '../demo_qr.dart';
import '../palette.dart';
import '../state.dart';
import '../widgets.dart';

class TicketScreen extends StatelessWidget {
  const TicketScreen({super.key, required this.ticket});

  final Ticket ticket;

  @override
  Widget build(BuildContext context) {
    final t = ticket;
    final palette = Palette.of(context);
    final facts = [
      ('Type', t.type),
      ('Passengers', t.passengers),
      ('Train', t.train),
      ('Class', t.travelClass),
      ('Booked', t.bookedLabel),
      ('Paid', rupees(t.paid)),
    ];
    return AppPage(
      title: t.isPass ? 'Travel pass' : 'Ticket booked',
      subtitle: 'Loopline sample ${t.id}',
      children: [
        Gutter(
          top: 20,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      color: Palette.red,
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _End('From', stations[t.from]),
                          const SizedBox(height: 12),
                          _End('To', stations[t.to]),
                        ],
                      ),
                    ),
                    Container(
                      color: Palette.plum,
                      padding: const EdgeInsets.all(12),
                      child: const Text(
                        'Demo, not valid for travel',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    LiveDisplay(ticket: t),
                    Container(
                      color: palette.soft,
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 18),
                      child: Column(
                        children: [
                          for (var i = 0; i < facts.length; i += 2)
                            Padding(
                              padding: const EdgeInsets.only(top: 14),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: _Fact(facts[i])),
                                  const SizedBox(width: 14),
                                  Expanded(child: _Fact(facts[i + 1])),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: ExcludeSemantics(
                      child: Center(
                        child: Transform.rotate(
                          angle: -0.42,
                          child: const Text(
                            'DEMO',
                            style: TextStyle(
                              fontSize: 92,
                              fontWeight: FontWeight.w800,
                              color: Color(0x2B4A1935),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Gutter(
          top: 18,
          child: PrimaryButton(
            'Book another',
            onPressed: () =>
                Navigator.of(context).popUntil((route) => route.isFirst),
          ),
        ),
      ],
    );
  }
}

class _End extends StatelessWidget {
  const _End(this.label, this.name);

  final String label, name;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 14),
          ),
          Text(
            name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 27,
              height: 1.15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      );
}

class _Fact extends StatelessWidget {
  const _Fact(this.fact);

  final (String, String) fact;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(fact.$1, style: TextStyle(fontSize: 14, color: palette.muted)),
        Text(
          fact.$2,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: palette.ink,
          ),
        ),
      ],
    );
  }
}

/// Shows the demo QR for five minutes, then hides it until restarted.
class LiveDisplay extends StatefulWidget {
  const LiveDisplay({super.key, required this.ticket});

  final Ticket ticket;

  @override
  State<LiveDisplay> createState() => _LiveDisplayState();
}

class _LiveDisplayState extends State<LiveDisplay>
    with SingleTickerProviderStateMixin {
  late final Timer _timer;
  late final AnimationController _train;

  @override
  void initState() {
    super.initState();
    _train = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();
    _timer = Timer.periodic(
      const Duration(milliseconds: 250),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    _train.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final left = widget.ticket.remaining(DateTime.now());
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: palette.soft,
        border: Border(bottom: BorderSide(color: palette.line, width: 2)),
      ),
      child: Column(
        children: left == Duration.zero
            ? [
                Text(
                  'Live display ended',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: palette.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'The QR code hides after 5 minutes.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: palette.ink),
                ),
                const SizedBox(height: 16),
                PrimaryButton(
                  'Show QR for 5 minutes',
                  onPressed: () => setState(
                    () => widget.ticket.restart(DateTime.now()),
                  ),
                ),
              ]
            : [
                const DemoQr(size: 208),
                const SizedBox(height: 12),
                Text(
                  'Live display ends in',
                  style: TextStyle(fontSize: 14, color: palette.muted),
                ),
                Text(
                  clock(left),
                  style: TextStyle(
                    fontSize: 34,
                    height: 1.15,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    color: palette.ink,
                  ),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: left.inMilliseconds / liveDuration.inMilliseconds,
                    minHeight: 8,
                    color: Palette.red,
                    backgroundColor: palette.line,
                  ),
                ),
                const SizedBox(height: 10),
                ExcludeSemantics(
                  child: SizedBox(
                    height: 26,
                    width: double.infinity,
                    child: AnimatedBuilder(
                      animation: _train,
                      child: Icon(Icons.train, color: palette.link),
                      builder: (_, child) => Align(
                        alignment: Alignment(_train.value * 2 - 1, 0),
                        child: child,
                      ),
                    ),
                  ),
                ),
              ],
      ),
    );
  }
}
