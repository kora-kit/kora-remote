enum BridgeFamily {
  fireTv('fire-tv'),
  androidTv('android-tv'),
  googleTv('google-tv');

  new(this.id);

  static const defaultPort = 5555;
  static const lowestPort = 5555;
  static const highestPort = 5585;

  static bool includes(String family) =>
      values.any((value) => value.id == family);

  final String id;
}
