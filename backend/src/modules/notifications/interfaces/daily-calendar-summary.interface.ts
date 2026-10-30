export interface DailyCalendarWindow {
  tag: 'supportive' | 'caution';
  /** Original local HH:mm:ss boundaries; endTime can be terminal 24:00:00. */
  startTime: string;
  endTime: string;
}

export interface DailyCalendarSummary {
  supportiveWindows: string;
  cautionWindows: string;
  windows: DailyCalendarWindow[];
}
