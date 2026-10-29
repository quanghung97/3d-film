import 'package:astara/l10n/app_localizations_vi.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final vi = AppLocalizationsVi();

  test('cycle labels distinguish Vedic dasha from Western periods', () {
    expect(vi.chartCycleLevel('vedic', 'maha'), 'Mahadasha');
    expect(vi.chartCycleLevel('western', 'maha'), 'Giai đoạn');
    expect(vi.chartCycleLevel('vedic', 'antar'), 'Antardasha');
    expect(vi.chartCycleLevel('western', 'antar'), 'Giai đoạn phụ');
  });

  test('cycle question labels preserve the selected calculation mode', () {
    expect(vi.chartCycleQuestionLevel('vedic', 'maha'), 'mahadasha');
    expect(vi.chartCycleQuestionLevel('western', 'maha'), 'Giai đoạn');
    expect(vi.chartCycleQuestionLevel('vedic', 'praty'), 'pratyantardasha');
    expect(vi.chartCycleQuestionLevel('western', 'praty'), 'Giai đoạn nhỏ');
  });

  test('transit tier labels keep Vedic and Western vocabulary separate', () {
    expect(vi.homeTransitChartTier('vedic', 'praty'), 'Pratyantardasha');
    expect(vi.homeTransitChartTier('western', 'praty'), 'Giai đoạn nhỏ');
    expect(vi.homeTransitChartTier('western', 'antar'), 'Giai đoạn phụ');
  });
}
