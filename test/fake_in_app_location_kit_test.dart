import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_location_kit/in_app_location_kit.dart';
import 'package:in_app_location_kit/maps.dart';
import 'package:in_app_location_kit/riverpod.dart';

class _FakeGpsService implements GpsService {
  _FakeGpsService({
    this.enabled = false,
    this.enableResult = true,
    this.throwsOnEnable,
  });

  bool enabled;
  bool enableResult;
  Object? throwsOnEnable;
  int requestCalls = 0;

  @override
  Future<bool> isEnabled() async => enabled;

  @override
  Future<bool> requestEnable() async {
    requestCalls++;
    if (throwsOnEnable != null) throw throwsOnEnable!;
    if (enableResult) enabled = true;
    return enableResult;
  }
}

class _GrantedPermission extends PermissionCoordinator {
  _GrantedPermission() : super(PermissionBackend.geolocator);

  @override
  Future<bool> isGranted() async => true;

  @override
  Future<LocationFlowFailure?> ensureGranted() async => null;
}

void main() {
  test('FakeInAppLocationKit returns success by default', () async {
    final kit = FakeInAppLocationKit();
    final result = await kit.fetchCurrentLocation();
    expect(result, isA<LocationFlowSuccess>());
    final fix = (result as LocationFlowSuccess).fix;
    expect(fix.latitude, 18.9389);
    expect(fix.formattedAddress, isNotNull);
  });

  test('FakeInAppLocationKit respects gps disabled', () async {
    final kit = FakeInAppLocationKit(gpsEnabled: false);
    final result = await kit.fetchCurrentLocation(requestGpsIfDisabled: false);
    expect(result, isA<LocationFlowError>());
    expect(
      (result as LocationFlowError).failure.type,
      LocationFlowFailureType.gpsDisabled,
    );
  });

  test('SharedPreferencesLocationStorage roundtrip json', () {
    final result = LocationFixResult(
      latitude: 1,
      longitude: 2,
      formattedAddress: 'Test',
    );
    final json = result.toJson();
    final restored = LocationFixResult.fromJson(json);
    expect(restored.latitude, 1);
    expect(restored.formattedAddress, 'Test');
  });

  test('InAppLocationKit.ensureReady enables GPS via GpsService', () async {
    final gps = _FakeGpsService(enabled: false, enableResult: true);
    final kit = InAppLocationKit(
      config: const InAppLocationConfig(
        gpsStabilizeDelay: Duration.zero,
        requestPermissionOnGpsEnable: false,
      ),
      gpsService: gps,
      permissionCoordinator: _GrantedPermission(),
    );
    final result = await kit.ensureReady();
    expect(result, isA<LocationFlowReady>());
    expect(gps.requestCalls, 1);
    kit.dispose();
  });

  test('InAppLocationKit.ensureReady turns PlatformException into gpsDisabled',
      () async {
    final gps = _FakeGpsService(
      enabled: false,
      throwsOnEnable: PlatformException(code: 'SERVICE_STATUS_DISABLED'),
    );
    final kit = InAppLocationKit(
      config: const InAppLocationConfig(
        gpsStabilizeDelay: Duration.zero,
        requestPermissionOnGpsEnable: false,
      ),
      gpsService: gps,
      permissionCoordinator: _GrantedPermission(),
    );
    final result = await kit.ensureReady();
    expect(result, isA<LocationFlowError>());
    expect(
      (result as LocationFlowError).failure.type,
      LocationFlowFailureType.gpsDisabled,
    );
    kit.dispose();
  });

  test('MapsAvailability and Riverpod entrypoint are accessible', () {
    expect(MapsAvailability.isConfigured(''), isFalse);
    expect(MapsAvailability.isConfigured('AIzaSyExampleKey123'), isTrue);
    expect(inAppLocationConfigProvider, isNotNull);
  });

  testWidgets('showDefaultLocationPermissionDialog uses strings and theme',
      (tester) async {
    bool? accepted;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (ctx) => ElevatedButton(
            onPressed: () async {
              accepted = await showDefaultLocationPermissionDialog(
                ctx,
                strings: const InAppLocationStrings(
                  permissionTitle: 'Allow location?',
                  permissionBody: 'Needed for check-in.',
                  notNow: 'Not now',
                  continueButton: 'Continue',
                ),
                theme: const InAppLocationTheme(
                  primaryColor: Color(0xFF1976D2),
                  dialogBorderRadius: 16,
                ),
              );
            },
            child: const Text('Go'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Go'));
    await tester.pumpAndSettle();
    expect(find.text('Allow location?'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(accepted, isTrue);
  });

  testWidgets(
      'showDefaultLocationSettingsDialog switches Turn on location to Open Settings on decline',
      (tester) async {
    var settingsOpened = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (ctx) => ElevatedButton(
            onPressed: () {
              showDefaultLocationSettingsDialog(
                ctx,
                LocationSettingsDialogType.gpsOff,
                const InAppLocationStrings(openSettings: 'Open settings'),
                canEnableInApp: true,
                onTurnOnInApp: () async => false,
                onOpenSettings: () => settingsOpened = true,
                disabledConfirmLabel: 'Check in',
              );
            },
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Turn on location'), findsOneWidget);
    await tester.tap(find.text('Turn on location'));
    await tester.pumpAndSettle();
    expect(find.text('Open settings'), findsOneWidget);
    await tester.tap(find.text('Open settings'));
    await tester.pumpAndSettle();
    expect(settingsOpened, isTrue);
  });

  testWidgets(
      'showDefaultLocationSettingsDialog recovers if onTurnOnInApp throws',
      (tester) async {
    var settingsOpened = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (ctx) => ElevatedButton(
            onPressed: () {
              showDefaultLocationSettingsDialog(
                ctx,
                LocationSettingsDialogType.gpsOff,
                const InAppLocationStrings(openSettings: 'Open settings'),
                canEnableInApp: true,
                onTurnOnInApp: () async => throw StateError('boom'),
                onOpenSettings: () => settingsOpened = true,
              );
            },
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Turn on location'));
    await tester.pumpAndSettle();
    expect(find.text('Open settings'), findsOneWidget);
    await tester.tap(find.text('Open settings'));
    await tester.pumpAndSettle();
    expect(settingsOpened, isTrue);
  });
}
