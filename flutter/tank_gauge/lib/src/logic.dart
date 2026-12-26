import 'enums.dart';
import 'models.dart';

TankAlarmState evaluateAlarms({
  required AlarmMode mode,
  required double value,
  double? hhValue,
  double? hValue,
  double? lValue,
  double? llValue,
  bool hhBit = false,
  bool hBit = false,
  bool lBit = false,
  bool llBit = false,
  double deadband = 0,
  TankAlarmState previous = TankAlarmState.none,
}) {
  if (mode == AlarmMode.bit) {
    return TankAlarmState(hh: hhBit, h: hBit, l: lBit, ll: llBit);
  }
  bool high(double? setPoint, bool wasActive) =>
      setPoint != null && value >= setPoint - (wasActive ? deadband : 0);
  bool low(double? setPoint, bool wasActive) =>
      setPoint != null && value <= setPoint + (wasActive ? deadband : 0);
  return TankAlarmState(
    hh: high(hhValue, previous.hh),
    h: high(hValue, previous.h),
    l: low(lValue, previous.l),
    ll: low(llValue, previous.ll),
  );
}

bool isCriticalLevel({
  required AlarmMode mode,
  required double value,
  double? hhValue,
  double? llValue,
  bool hhBit = false,
  bool llBit = false,
}) {
  if (mode == AlarmMode.bit) return hhBit || llBit;
  return (llValue != null && value <= llValue) ||
      (hhValue != null && value >= hhValue);
}

TankStatus resolveStatus(TankStatus status, double percentage) {
  if (status == TankStatus.outOfService) return status;
  if (percentage >= 100) return TankStatus.full;
  if (percentage <= 0) return TankStatus.empty;
  return status;
}

String formatQuantity(double value, {int maxDecimals = 2}) {
  var text = value.toStringAsFixed(maxDecimals);
  if (text.contains('.')) {
    text = text.replaceFirst(RegExp(r'0+$'), '');
    if (text.endsWith('.')) text = text.substring(0, text.length - 1);
  }
  final negative = text.startsWith('-');
  if (negative) text = text.substring(1);
  final parts = text.split('.');
  final digits = parts[0];
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  final fraction = parts.length > 1 ? '.${parts[1]}' : '';
  return '${negative ? '-' : ''}$buffer$fraction';
}

String formatRulerValue(double value) {
  if (value == 0) return '0';
  var text = value.toStringAsFixed(2);
  text = text.replaceFirst(RegExp(r'0+$'), '');
  if (text.endsWith('.')) text = text.substring(0, text.length - 1);
  return text;
}
