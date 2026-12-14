enum WearableDevice {
  appleWatch('Apple Watch'),
  oura('Oura Ring'),
  whoop('WHOOP'),
  garmin('Garmin'),
  fitbit('Fitbit'),
  samsung('Samsung Galaxy Watch'),
  other('Another device'),
  none('No wearable');

  const WearableDevice(this.title);

  final String title;

  bool get isWearable => this != none;

  static WearableDevice? fromTitle(Object? value) {
    for (final device in values) {
      if (device.title == value) return device;
    }
    return null;
  }

  static List<WearableDevice> availableOn({required bool ios}) => [
    for (final device in values)
      if (ios ? device != samsung : device != appleWatch) device,
  ];
}
