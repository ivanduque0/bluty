import 'package:flutter/material.dart';

/// Floats the log viewer button over every screen, bottom right, in builds with
/// debugging tools (dev and staging): BLE problems show up on any screen, in
/// the field, with no laptop attached.
class DebugLogsOverlay extends StatelessWidget {
  const DebugLogsOverlay({
    required this.enabled,
    required this.onOpen,
    required this.child,
    super.key,
  });

  final bool enabled;
  final VoidCallback onOpen;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    return Stack(
      children: [
        child,
        Positioned(
          right: 16,
          // Above the tab bar.
          bottom: MediaQuery.viewPaddingOf(context).bottom + 96,
          child: DebugLogsButton(onPressed: onOpen),
        ),
      ],
    );
  }
}

/// Small and translucent, so it doesn't pass for part of the app.
class DebugLogsButton extends StatelessWidget {
  const DebugLogsButton({required this.onPressed, super.key});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'Logs',
    child: Material(
      color: const Color(0xD90E1B2B),
      shape: const CircleBorder(),
      elevation: 4,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: const SizedBox.square(
          dimension: 52,
          child: Icon(Icons.bug_report_outlined, color: Colors.white),
        ),
      ),
    ),
  );
}
