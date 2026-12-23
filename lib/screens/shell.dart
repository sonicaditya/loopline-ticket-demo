import 'package:flutter/material.dart';

import '../palette.dart';
import '../state.dart';
import '../widgets.dart';
import 'home.dart';
import 'ticket.dart';

class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final nav = NavigationBar(
      selectedIndex: _tab,
      onDestinationSelected: (i) => setState(() => _tab = i),
      backgroundColor: Palette.of(context).background,
      destinations: const [
        NavigationDestination(icon: Icon(Icons.train), label: 'Book'),
        NavigationDestination(
          icon: Icon(Icons.confirmation_number_outlined),
          label: 'My tickets',
        ),
      ],
    );
    return _tab == 0
        ? HomeScreen(nav: nav)
        : _TicketList(nav: nav, onBook: () => setState(() => _tab = 0));
  }
}

class _TicketList extends StatelessWidget {
  const _TicketList({required this.nav, required this.onBook});

  final Widget nav;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return AppPage(
      title: 'My tickets',
      canGoBack: false,
      bottom: nav,
      children: [
        for (final t in state.tickets)
          ListRow(
            title: '${stations[t.from]} to ${stations[t.to]}',
            subtitle: '${t.type}, ${t.bookedLabel}',
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => TicketScreen(ticket: t)),
            ),
          ),
        if (state.tickets.isEmpty)
          Gutter(
            top: 56,
            child: Column(
              children: [
                const Text(
                  'No tickets yet',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                const Text('Tickets you book will show up here.'),
                const SizedBox(height: 20),
                PrimaryButton('Book a ticket', onPressed: onBook),
              ],
            ),
          ),
      ],
    );
  }
}
