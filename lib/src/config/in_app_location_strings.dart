/// All user-visible copy for default widgets — override per app / locale.
class InAppLocationStrings {
  const InAppLocationStrings({
    this.permissionTitle = 'Find places near you',
    this.permissionBody =
        'We use your location to show nearby options and accurate delivery. '
        'Your location is only used to improve your experience.',
    this.allowLocationButton = 'Allow Location',
    this.turnOnLocationButton = 'Turn on location',
    this.turningOnLocationButton = 'Turning on location...',
    this.notNow = 'Not now',
    this.continueButton = 'Continue',
    this.manualEntryButton = 'Enter location manually',
    this.useCurrentLocationButton = 'Use current location',
    this.checkingLocation = 'Checking location...',
    this.fetchingLocation = 'Fetching your location...',
    this.usingLocation = 'Using location',
    this.findingNearYou = 'Finding places near you',
    this.settingUpLocation = 'Setting up your location',
    this.gpsOffDialogTitle = 'Location is off',
    this.gpsOffDialogBody =
        'Turn on location in Settings so we can find your address.',
    this.permissionDeniedForeverTitle = 'Location permission required',
    this.permissionDeniedForeverBody =
        'Location permission is permanently denied. Please enable it in app settings.',
    this.cancel = 'Cancel',
    this.openSettings = 'Open Settings',
    this.retry = 'Retry',
    this.permissionDeniedSnack =
        'Location permission is required to use this feature',
    this.gpsDisabledSnack = 'Location services are disabled. Please enable GPS.',
    this.mapConfirmButton = 'Confirm location',
    this.mapSearchHint = 'Search area or move the pin',
    this.mapsApiKeyMissingTitle = 'Google Maps not configured',
    this.mapsApiKeyMissingBody =
        'Add your Maps API key to the host app (Android manifest / iOS Info.plist). '
        'See the package README — Maps section.',
  });

  final String permissionTitle;
  final String permissionBody;
  final String allowLocationButton;
  final String turnOnLocationButton;
  final String turningOnLocationButton;
  final String notNow;
  final String continueButton;
  final String manualEntryButton;
  final String useCurrentLocationButton;
  final String checkingLocation;
  final String fetchingLocation;
  final String usingLocation;
  final String findingNearYou;
  final String settingUpLocation;
  final String gpsOffDialogTitle;
  final String gpsOffDialogBody;
  final String permissionDeniedForeverTitle;
  final String permissionDeniedForeverBody;
  final String cancel;
  final String openSettings;
  final String retry;
  final String permissionDeniedSnack;
  final String gpsDisabledSnack;
  final String mapConfirmButton;
  final String mapSearchHint;
  final String mapsApiKeyMissingTitle;
  final String mapsApiKeyMissingBody;
}
