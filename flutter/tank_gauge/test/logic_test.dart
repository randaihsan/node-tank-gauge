import 'package:flutter_test/flutter_test.dart';
import 'package:tank_gauge/src/logic.dart';
import 'package:tank_gauge/tank_gauge.dart';

void main() {
  group('evaluateAlarms', () {
    test('value mode compares the level with the set points', () {
      final state = evaluateAlarms(
        mode: AlarmMode.value,
        value: 9600,
        hhValue: 9500,
        hValue: 9000,
        lValue: 1000,
        llValue: 500,
      );
      expect(state, const TankAlarmState(hh: true, h: true));
      expect(state.critical, isTrue);
    });

    test('missing set points never trigger', () {
      final state = evaluateAlarms(mode: AlarmMode.value, value: 0);
      expect(state.any, isFalse);
    });

    test('deadband keeps an active high alarm latched', () {
      var state = evaluateAlarms(
        mode: AlarmMode.value,
        value: 9000,
        hValue: 9000,
        deadband: 100,
      );
      expect(state.h, isTrue);

      state = evaluateAlarms(
        mode: AlarmMode.value,
        value: 8950,
        hValue: 9000,
        deadband: 100,
        previous: state,
      );
      expect(state.h, isTrue, reason: 'still inside the deadband');

      state = evaluateAlarms(
        mode: AlarmMode.value,
        value: 8899,
        hValue: 9000,
        deadband: 100,
        previous: state,
      );
      expect(state.h, isFalse, reason: 'left the deadband');

      state = evaluateAlarms(
        mode: AlarmMode.value,
        value: 8950,
        hValue: 9000,
        deadband: 100,
        previous: state,
      );
      expect(state.h, isFalse, reason: 'deadband only applies while active');
    });

    test('deadband keeps an active low alarm latched', () {
      var state = evaluateAlarms(
        mode: AlarmMode.value,
        value: 500,
        lValue: 500,
        deadband: 50,
      );
      state = evaluateAlarms(
        mode: AlarmMode.value,
        value: 540,
        lValue: 500,
        deadband: 50,
        previous: state,
      );
      expect(state.l, isTrue);
      state = evaluateAlarms(
        mode: AlarmMode.value,
        value: 551,
        lValue: 500,
        deadband: 50,
        previous: state,
      );
      expect(state.l, isFalse);
    });

    test('bit mode passes the booleans through', () {
      final state = evaluateAlarms(
        mode: AlarmMode.bit,
        value: 9999,
        hhValue: 1,
        lBit: true,
      );
      expect(state, const TankAlarmState(l: true));
    });
  });

  group('resolveStatus', () {
    test('derives full and empty from the level', () {
      expect(resolveStatus(TankStatus.filling, 100), TankStatus.full);
      expect(resolveStatus(TankStatus.distribution, 0), TankStatus.empty);
      expect(resolveStatus(TankStatus.filling, 55), TankStatus.filling);
    });

    test('out of service always wins', () {
      expect(
        resolveStatus(TankStatus.outOfService, 100),
        TankStatus.outOfService,
      );
      expect(
        resolveStatus(TankStatus.outOfService, 0),
        TankStatus.outOfService,
      );
    });
  });

  group('formatting', () {
    test('formatQuantity groups thousands and trims zeros', () {
      expect(formatQuantity(0), '0');
      expect(formatQuantity(950), '950');
      expect(formatQuantity(12500), '12,500');
      expect(formatQuantity(1234567.5), '1,234,567.5');
      expect(formatQuantity(1000.129), '1,000.13');
    });

    test('formatRulerValue keeps at most two decimals', () {
      expect(formatRulerValue(0), '0');
      expect(formatRulerValue(5000), '5000');
      expect(formatRulerValue(2.5), '2.5');
      expect(formatRulerValue(3.333333), '3.33');
    });
  });
}
