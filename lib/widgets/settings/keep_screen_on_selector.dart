import 'package:flutter/material.dart';
import 'package:superiper_app/widgets/settings/utils/keep_screen_on.dart';

class KeepScreenOnSelector extends StatelessWidget {
  const KeepScreenOnSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: keepScreenOn,
      builder: (context, enabled, _) => Switch(
        value: enabled,
        onChanged: (v) => keepScreenOn.value = v,
      ),
    );
  }
}
