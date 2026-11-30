typedef Astara3dAuthoredReading = ({
  int house,
  String topic,
  String planet,
  String sign,
  String text,
});

/// Exact authored house/topic/planet/sign readings supplied by the demo.
final class Astara3dAuthoredContent {
  const Astara3dAuthoredContent(this.source);

  final Map<String, dynamic> source;

  Astara3dAuthoredReading? lookup({
    required Object? house,
    required String? topic,
    required String? planet,
    required String? sign,
  }) {
    final houseNumber = _houseNumber(house);
    final topicKey = _key(topic);
    final planetKey = _key(planet);
    final signKey = _key(sign);
    if (houseNumber == null ||
        topicKey.isEmpty ||
        planetKey.isEmpty ||
        signKey.isEmpty) {
      return null;
    }
    final houseTopics = source['$houseNumber'];
    final topicPlanets = houseTopics is Map ? houseTopics[topicKey] : null;
    final planetSigns = topicPlanets is Map ? topicPlanets[planetKey] : null;
    final text = planetSigns is Map ? planetSigns[signKey] : null;
    if (text is! String) return null;
    return (
      house: houseNumber,
      topic: topicKey,
      planet: _capitalized(planetKey),
      sign: _capitalized(signKey),
      text: text,
    );
  }

  List<String> topics(Object? house) {
    final number = _houseNumber(house);
    final houseTopics = number == null ? null : source['$number'];
    if (houseTopics is! Map) return const [];
    return houseTopics.keys.whereType<String>().toList()..sort();
  }

  static int? _houseNumber(Object? value) {
    if (value is int) return value >= 1 && value <= 12 ? value : null;
    if (value is! String) return null;
    final match = RegExp(
      r'^h?0*(\d{1,2})$',
      caseSensitive: false,
    ).firstMatch(value.trim());
    final number = match == null ? null : int.tryParse(match.group(1)!);
    return number != null && number >= 1 && number <= 12 ? number : null;
  }

  static String _key(String? value) => value?.trim().toLowerCase() ?? '';

  static String _capitalized(String value) =>
      '${value[0].toUpperCase()}${value.substring(1)}';
}
