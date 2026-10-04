import 'package:lifelight/domain/calendar/entities/calendar_time_window.dart';

/// Stand-in windows for the Personalized Calendar until its backend contract
/// is settled (Figma `2174:26629`): every day shows the same four windows.
abstract final class CalendarPersonalizedMock {
  static List<CalendarTimeWindow> windowsFor(DateTime day) {
    DateTime at(int hour, int minute) =>
        DateTime(day.year, day.month, day.day, hour, minute);

    return [
      CalendarTimeWindow(
        id: 'w1',
        start: at(10, 55),
        end: at(11, 55),
        polarity: CalendarWindowPolarity.lucky,
        description:
            'Thời điểm thuận lợi để khởi hành, đón nhận năng lượng tích cực.',
      ),
      CalendarTimeWindow(
        id: 'w2',
        start: at(13, 40),
        end: at(14, 55),
        polarity: CalendarWindowPolarity.lucky,
        description:
            'Thời điểm lý tưởng cho công việc sáng tạo, học tập và giải quyết '
            'vấn đề.',
      ),
      CalendarTimeWindow(
        id: 'w3',
        start: at(13, 40),
        end: at(14, 55),
        polarity: CalendarWindowPolarity.badLuck,
        description:
            'Thời điểm lý tưởng cho công việc sáng tạo, học tập và giải quyết '
            'vấn đề.',
      ),
      CalendarTimeWindow(
        id: 'w4',
        start: at(13, 40),
        end: at(14, 55),
        polarity: CalendarWindowPolarity.lucky,
        description:
            'Thời điểm lý tưởng cho công việc sáng tạo, học tập và giải quyết '
            'vấn đề.',
      ),
    ];
  }
}
