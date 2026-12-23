import 'package:flutter_test/flutter_test.dart';
import 'package:loopline/state.dart';

void main() {
  test('fare follows stops, passengers and options', () {
    final s = AppState();
    expect(s.stops, 7);
    expect(s.fare, 15);
    s.children = 1;
    expect(s.fare, 22.5);
    s.trip = 'Return';
    expect(s.fare, 45);
    s.concession = true;
    expect(s.fare, 22.5);
  });

  test('wallet gives 3% off and is charged', () {
    final s = AppState()..payment = wallet;
    expect(s.due, 14.55);
    s.buy(DateTime(2026));
    expect(s.balance, 105.45);
    expect(s.tickets, hasLength(1));
  });

  test('live display lasts five minutes and can restart', () {
    final start = DateTime(2026, 1, 1, 9);
    final t = AppState().buy(start);
    expect(clock(t.remaining(start)), '5:00');
    final later = start.add(const Duration(minutes: 6));
    expect(t.remaining(later), Duration.zero);
    t.restart(later);
    expect(clock(t.remaining(later)), '5:00');
  });

  test('every station can reach every line terminus', () {
    final ends = {
      for (final l in railLines) ...[l.stops.first, l.stops.last],
    }.map(stationId);
    for (var i = 0; i < stations.length; i++) {
      for (final end in ends) {
        final path = findRoute(i, end).path;
        expect(path.first, i);
        expect(path.last, end);
      }
    }
  });

  test('routes are direct where possible and change where needed', () {
    TrainRoute go(String a, String b) => findRoute(stationId(a), stationId(b));
    expect(go('Borivali', 'Churchgate').changes, isEmpty);
    expect(go('CSMT', 'Khopoli').changes, isEmpty);
    expect(go('Thane', 'Panvel').changes, isEmpty);
    expect(go('Churchgate', 'Thane').changes, [stationId('Dadar')]);
    expect(go('Kasara', 'Khopoli').changes, [stationId('Kalyan')]);
  });

  test('old names still find their stations', () {
    expect(stationMatches(stationId('CSMT'), 'VT'), isTrue);
    expect(stationMatches(stationId('Prabhadevi'), 'Elphinstone'), isTrue);
  });
}
