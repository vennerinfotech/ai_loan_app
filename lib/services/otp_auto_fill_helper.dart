import 'dart:async';

import 'package:flutter/widgets.dart';

/// Central switch for test OTP auto-fill across all OTP screens.
/// Set [enableTestOtpAutoFill] to `false` for production so users enter OTP manually.
const bool enableTestOtpAutoFill = true;

/// Delay before auto-filling test OTPs into Pinput (set to `Duration.zero` for instant fill).
const Duration testOtpAutoFillDelay = Duration(seconds: 4);

/// Schedules a delayed OTP prefill into [controller], skipping if
/// [enableTestOtpAutoFill] is `false`, canceled/disposed, or the user already typed.
Timer? scheduleOtpAutoFill({
  required TextEditingController controller,
  required String otp,
  Duration delay = testOtpAutoFillDelay,
  bool Function()? canFill,
  void Function(String otp)? onFilled,
}) {
  if (!enableTestOtpAutoFill) return null;

  return Timer(delay, () {
    if (canFill != null && !canFill()) return;
    if (controller.text.isNotEmpty) return;
    controller.value = TextEditingValue(
      text: otp,
      selection: TextSelection.collapsed(offset: otp.length),
    );
    onFilled?.call(otp);
  });
}
