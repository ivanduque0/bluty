import 'package:bluty/core/theme/bluty_colors.dart';
import 'package:bluty/features/opening/domain/opening_membership.dart';
import 'package:bluty/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// Who a gate is for: a car, a person, or a door when it isn't known. Grey and
/// with a small lock when it can't be opened.
class GateIcon extends StatelessWidget {
  const GateIcon({
    required this.type,
    required this.granted,
    required this.color,
    required this.background,
    super.key,
  });

  final GateType type;
  final bool granted;

  /// Of the way of opening, when `granted`.
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = BlutyColors.of(context);

    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: granted ? background : c.surfaceAlt,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            switch (type) {
              GateType.vehicle => Icons.directions_car_outlined,
              GateType.pedestrian => Icons.directions_walk_rounded,
              GateType.unknown => Icons.sensor_door_outlined,
            },
            color: granted ? color : c.inkMuted,
            semanticLabel: switch (type) {
              GateType.vehicle => l10n.gateTypeVehicle,
              GateType.pedestrian => l10n.gateTypePedestrian,
              GateType.unknown => null,
            },
          ),
          if (!granted)
            Positioned(
              right: 4,
              bottom: 4,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: c.surfaceAlt,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.lock_rounded, size: 14, color: c.inkMuted),
              ),
            ),
        ],
      ),
    );
  }
}
