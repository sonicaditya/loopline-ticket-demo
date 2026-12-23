import 'package:flutter/material.dart';

import 'network.dart';

export 'network.dart';

const wallet = 'Loopline wallet';
const liveDuration = Duration(minutes: 5);

String rupees(double n) =>
    '₹${n == n.roundToDouble() ? n.toStringAsFixed(0) : n.toStringAsFixed(2)}';

String clock(Duration d) {
  final seconds = (d.inMilliseconds / 1000).ceil();
  return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
}

class Trip {
  const Trip(this.from, this.to);
  final int from, to;
}

class Ticket {
  Ticket({
    required this.id,
    required this.isPass,
    required this.from,
    required this.to,
    required this.type,
    required this.passengers,
    required this.train,
    required this.travelClass,
    required this.paid,
    required this.bookedAt,
  }) : liveUntil = bookedAt.add(liveDuration);

  final int id, from, to;
  final bool isPass;
  final String type, passengers, train, travelClass;
  final double paid;
  final DateTime bookedAt;
  DateTime liveUntil;

  Duration remaining(DateTime now) {
    final left = liveUntil.difference(now);
    return left.isNegative ? Duration.zero : left;
  }

  void restart(DateTime now) => liveUntil = now.add(liveDuration);

  String get bookedLabel {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final h = bookedAt.hour % 12 == 0 ? 12 : bookedAt.hour % 12;
    final m = bookedAt.minute.toString().padLeft(2, '0');
    final half = bookedAt.hour < 12 ? 'am' : 'pm';
    return '${bookedAt.day} ${months[bookedAt.month - 1]}, $h:$m $half';
  }
}

class AppState extends ChangeNotifier {
  bool isPass = false;
  int from = stationId('Dadar'), to = stationId('Andheri');
  String train = 'Standard';
  String trip = 'One way';
  String passLength = 'Monthly';
  String travelClass = 'Second';
  int adults = 1, children = 0;
  bool concession = false;
  String? payment;
  double balance = 120;
  final List<Ticket> tickets = [];
  List<Trip> recent = [
    Trip(stationId('Borivali'), stationId('Churchgate')),
    Trip(stationId('Thane'), stationId('CSMT')),
    Trip(stationId('Bandra'), stationId('Vashi')),
  ];
  int _nextId = 1042;

  void update(VoidCallback change) {
    change();
    notifyListeners();
  }

  (int, int)? _routeKey;
  TrainRoute _route = const TrainRoute([], []);

  TrainRoute get route {
    if (_routeKey != (from, to)) {
      _routeKey = (from, to);
      _route = findRoute(from, to);
    }
    return _route;
  }

  int get stops => route.stops;

  double get fare {
    double one = 5.0 + 5 * (stops / 6).ceil();
    if (train == 'Air-conditioned') one *= 3;
    if (travelClass == 'First') one *= 4;
    if (isPass) return one * (passLength == 'Monthly' ? 20 : 54);
    final total =
        one * (adults + children * 0.5) * (trip == 'Return' ? 2 : 1);
    return concession ? total / 2 : total;
  }

  /// Fare after the 3% wallet discount, if the wallet is selected.
  double get due => payment == wallet ? (fare * 97).round() / 100 : fare;

  bool get needsTopUp => payment == wallet && due > balance;

  void swap() => update(() {
        final old = from;
        from = to;
        to = old;
      });

  void chooseStation({required bool isFrom, required int station}) =>
      update(() {
        if (isFrom) {
          if (station == to) to = from;
          from = station;
        } else {
          if (station == from) from = to;
          to = station;
        }
      });

  Ticket buy(DateTime now) {
    final paid = due;
    if (payment == wallet) balance = ((balance - paid) * 100).round() / 100;
    final ticket = Ticket(
      id: _nextId++,
      isPass: isPass,
      from: from,
      to: to,
      type: isPass ? '$passLength pass' : trip,
      passengers: isPass
          ? '1 adult'
          : [
              if (adults > 0) '$adults adult',
              if (children > 0) '$children child',
            ].join(', '),
      train: train,
      travelClass: travelClass,
      paid: paid,
      bookedAt: now,
    );
    tickets.insert(0, ticket);
    recent = [
      Trip(from, to),
      ...recent.where((r) => r.from != from || r.to != to),
    ].take(3).toList();
    payment = null;
    notifyListeners();
    return ticket;
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
