import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_pantry/pantry.dart';

void main() {
  final today = DateTime(2026, 12, 3);
  DateTime inDays(int n) => today.add(Duration(days: n));
  Item item(String name, int days) =>
      Item(name: name, expiry: inDays(days), quantity: 1, unit: 'pcs');

  // ---------------------------------------------------------------- status rule
  test('-1 day is Expired', () {
    expect(statusFor(-1), 'Expired');
  });

  test('0 days (today) is Soon', () {
    expect(statusFor(0), 'Soon');
  });

  test('my threshold (3 days) is Soon', () {
    expect(statusFor(soonThreshold), 'Soon');
  });

  test('threshold + 1 (4 days) is OK', () {
    expect(statusFor(soonThreshold + 1), 'OK');
  });

  test('daysLeft counts calendar days, not hours', () {
    final morning = DateTime(2026, 12, 3, 8, 0);
    final lateExpiry = DateTime(2026, 12, 6, 23, 59);
    expect(daysLeft(lateExpiry, morning), 3);
  });

  // ---------------------------------------------------------------- sort rule
  test('sort: fewest days left first', () {
    final list = [item('Milk', 5), item('Eggs', -1), item('Bread', 2)];
    sortItems(list, today);
    expect(list.map((i) => i.name).toList(), ['Eggs', 'Bread', 'Milk']);
  });

  test('sort tie-break: same days left -> A-Z by name', () {
    final list = [item('yogurt', 2), item('Cheese', 2), item('apples', 2), item('Rice', 0)];
    sortItems(list, today);
    expect(list.map((i) => i.name).toList(), ['Rice', 'apples', 'Cheese', 'yogurt']);
  });
}
