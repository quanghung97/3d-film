/// Presentation data needed to render one Life Map house row.
final class LifeMapHouseRowData {
  const LifeMapHouseRowData({this.number, this.title, this.meaning});

  /// The backend house number, when supplied by the chart engine.
  final int? number;

  /// The display title for the house, such as its Sanskrit name or sign.
  final String? title;

  /// The backend-provided free-form meaning for the house.
  final String? meaning;
}
