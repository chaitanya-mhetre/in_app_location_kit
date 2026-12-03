import 'package:flutter/material.dart';

import '../config/in_app_location_strings.dart';
import '../config/in_app_location_theme.dart';
import '../models/location_flow_failure.dart';

enum LocationSettingsDialogType {
  gpsOff,
  permissionDeniedForever,
  permissionDenied,
  unavailable,
}

/// Shows default Material dialogs; replace via [SettingsDialogBuilder].
typedef SettingsDialogBuilder = Future<bool?> Function(
  BuildContext context,
  LocationSettingsDialogType type,
  InAppLocationStrings strings,
);

/// Shows the kit's themed rationale dialog before requesting runtime location
/// permission. Returns `true` when the user chooses to continue.
Future<bool> showDefaultLocationPermissionDialog(
  BuildContext context, {
  InAppLocationStrings strings = const InAppLocationStrings(),
  InAppLocationTheme theme = const InAppLocationTheme(),
}) async {
  final base = Theme.of(context);
  final merged = theme.mergeWith(base);
  final go = await showDialog<bool>(
    context: context,
    builder: (ctx) => Theme(
      data: merged,
      child: AlertDialog(
        title: Text(strings.permissionTitle, style: theme.titleStyle),
        content: Text(strings.permissionBody, style: theme.bodyStyle),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(strings.notNow),
          ),
          FilledButton(
            style: theme.filledButtonStyle(merged),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(strings.continueButton),
          ),
        ],
      ),
    ),
  );
  return go ?? false;
}

Future<bool?> showDefaultLocationSettingsDialog(
  BuildContext context,
  LocationSettingsDialogType type,
  InAppLocationStrings strings, {
  InAppLocationTheme theme = const InAppLocationTheme(),
  String? titleOverride,
  String? bodyOverride,
  bool canEnableInApp = false,
  Future<bool> Function()? onTurnOnInApp,
  VoidCallback? onOpenSettings,
  String? disabledConfirmLabel,
}) {
  final title = titleOverride ??
      switch (type) {
        LocationSettingsDialogType.gpsOff => strings.gpsOffDialogTitle,
        LocationSettingsDialogType.permissionDeniedForever ||
        LocationSettingsDialogType.permissionDenied =>
          strings.permissionDeniedForeverTitle,
        LocationSettingsDialogType.unavailable => strings.gpsOffDialogTitle,
      };
  final body = bodyOverride ??
      switch (type) {
        LocationSettingsDialogType.gpsOff => strings.gpsOffDialogBody,
        LocationSettingsDialogType.permissionDeniedForever ||
        LocationSettingsDialogType.permissionDenied =>
          strings.permissionDeniedForeverBody,
        LocationSettingsDialogType.unavailable => strings.gpsDisabledSnack,
      };

  final base = Theme.of(context);
  final merged = theme.mergeWith(base);
  var allowInApp =
      type == LocationSettingsDialogType.gpsOff &&
      canEnableInApp &&
      onTurnOnInApp != null;
  var busy = false;

  return showDialog<bool>(
    context: context,
    builder: (ctx) => Theme(
      data: merged,
      child: StatefulBuilder(
        builder: (ctx, setState) {
          final showSettingsAction =
              type != LocationSettingsDialogType.unavailable;
          return AlertDialog(
            title: Text(title, style: theme.titleStyle),
            content: Text(body, style: theme.bodyStyle),
            actions: [
              TextButton(
                onPressed: busy ? null : () => Navigator.pop(ctx, false),
                child: Text(strings.cancel),
              ),
              if (showSettingsAction)
                if (allowInApp)
                  TextButton(
                    onPressed: busy
                        ? null
                        : () async {
                            setState(() => busy = true);
                            var enabled = false;
                            try {
                              enabled = await onTurnOnInApp!();
                            } catch (_) {
                              enabled = false;
                            }
                            if (!ctx.mounted) return;
                            if (enabled) {
                              Navigator.pop(ctx, true);
                            } else {
                              setState(() {
                                busy = false;
                                allowInApp = false;
                              });
                            }
                          },
                    child: Text(
                      busy
                          ? strings.turningOnLocationButton
                          : strings.turnOnLocationButton,
                    ),
                  )
                else
                  TextButton(
                    onPressed: () {
                      if (onOpenSettings != null) {
                        onOpenSettings();
                      } else {
                        Navigator.pop(ctx, true);
                      }
                    },
                    child: Text(strings.openSettings),
                  ),
              if (disabledConfirmLabel != null)
                FilledButton(
                  style: theme.filledButtonStyle(merged),
                  onPressed: null,
                  child: Text(disabledConfirmLabel),
                ),
            ],
          );
        },
      ),
    ),
  );
}

LocationSettingsDialogType? dialogTypeForFailure(
  LocationFlowFailure failure, {
  bool includeUnavailable = false,
}) {
  switch (failure.type) {
    case LocationFlowFailureType.gpsDisabled:
      return LocationSettingsDialogType.gpsOff;
    case LocationFlowFailureType.permissionDeniedForever:
      return LocationSettingsDialogType.permissionDeniedForever;
    case LocationFlowFailureType.permissionDenied:
      return includeUnavailable
          ? LocationSettingsDialogType.permissionDenied
          : null;
    case LocationFlowFailureType.positionTimeout:
    case LocationFlowFailureType.positionUnavailable:
    case LocationFlowFailureType.geocodeFailed:
      return includeUnavailable
          ? LocationSettingsDialogType.unavailable
          : null;
    case LocationFlowFailureType.cancelled:
    case LocationFlowFailureType.unknown:
      return null;
  }
}
