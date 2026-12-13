import 'package:flutter_grocery/features/order/domain/reposotories/order_repo.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final OrderRepo repo = OrderRepo(dioClient: null, sharedPreferences: null);

  group('Delivery schedule cut-off rules', () {
    test('Monday returns upcoming Wednesday and Sunday', () {
      // 2026-12-14 is Monday
      final dates = repo.getDeliveryDateList(referenceNow: DateTime(2026, 12, 14, 18, 0));
      expect(dates, [DateTime(2026, 12, 16), DateTime(2026, 12, 20)]);
    });

    test('Tuesday 7:59 AM (before cut-off) still allows Wednesday and Sunday', () {
      // 2026-12-15 is Tuesday
      final dates = repo.getDeliveryDateList(referenceNow: DateTime(2026, 12, 15, 7, 59));
      expect(dates, [DateTime(2026, 12, 16), DateTime(2026, 12, 20)]);
    });

    test('Tuesday 8:00 AM (at cut-off) moves to upcoming Sunday and following Wednesday', () {
      // 2026-12-15 is Tuesday
      final dates = repo.getDeliveryDateList(referenceNow: DateTime(2026, 12, 15, 8, 0));
      expect(dates, [DateTime(2026, 12, 20), DateTime(2026, 12, 23)]);
    });

    test('Wednesday returns upcoming Sunday and following Wednesday', () {
      // 2026-12-16 is Wednesday
      final dates = repo.getDeliveryDateList(referenceNow: DateTime(2026, 12, 16, 10, 0));
      expect(dates, [DateTime(2026, 12, 20), DateTime(2026, 12, 23)]);
    });

    test('Friday returns upcoming Sunday and following Wednesday', () {
      // 2026-12-18 is Friday
      final dates = repo.getDeliveryDateList(referenceNow: DateTime(2026, 12, 18, 15, 0));
      expect(dates, [DateTime(2026, 12, 20), DateTime(2026, 12, 23)]);
    });

    test('Saturday 7:59 AM (before cut-off) still allows Sunday and Wednesday', () {
      // 2026-12-19 is Saturday
      final dates = repo.getDeliveryDateList(referenceNow: DateTime(2026, 12, 19, 7, 59));
      expect(dates, [DateTime(2026, 12, 20), DateTime(2026, 12, 23)]);
    });

    test('Saturday 8:00 AM (at cut-off) moves to upcoming Wednesday and following Sunday', () {
      // 2026-12-19 is Saturday
      final dates = repo.getDeliveryDateList(referenceNow: DateTime(2026, 12, 19, 8, 0));
      expect(dates, [DateTime(2026, 12, 23), DateTime(2026, 12, 27)]);
    });

    test('Sunday returns upcoming Wednesday and following Sunday', () {
      // 2026-12-13 is Sunday
      final dates = repo.getDeliveryDateList(referenceNow: DateTime(2026, 12, 13, 20, 57));
      expect(dates, [DateTime(2026, 12, 16), DateTime(2026, 12, 20)]);
    });

    test('UTC input converts accurately to IST (02:29 UTC = 07:59 IST vs 02:30 UTC = 08:00 IST)', () {
      // Tuesday 2026-12-15 02:29 UTC == 07:59 AM IST (before cut-off)
      final beforeCutoff = repo.getDeliveryDateList(referenceNow: DateTime.utc(2026, 12, 15, 2, 29));
      expect(beforeCutoff, [DateTime(2026, 12, 16), DateTime(2026, 12, 20)]);

      // Tuesday 2026-12-15 02:30 UTC == 08:00 AM IST (at cut-off -> slot closed)
      final atCutoff = repo.getDeliveryDateList(referenceNow: DateTime.utc(2026, 12, 15, 2, 30));
      expect(atCutoff, [DateTime(2026, 12, 20), DateTime(2026, 12, 23)]);
    });
  });
}
