import 'package:flutter_test/flutter_test.dart';
import 'package:loopline/state.dart';

void main() {
  test('fare follows stops, passengers and options', () {
    final s = AppState();
    expect(s.fare, 20);
    s.children = 1;
    expect(s.fare, 30);
    s.trip = 'Return';
    expect(s.fare, 60);
    s.concession = true;
    expect(s.fare, 30);
  });

  test('wallet gives 3% off and is charged', () {
    final s = AppState()..payment = wallet;
    expect(s.due, 19.4);
    s.buy(DateTime(2026));
    expect(s.balance, 100.6);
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
}
