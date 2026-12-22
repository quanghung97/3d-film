export type NarrationSegment = { id: string; start: number; speechDuration: number; duration: number };
export type NarrationPlan = {
  streaming?: boolean;
  filmId?: string;
  openingDuration: number;
  closingDuration: number;
  totalDuration: number;
  segments: NarrationSegment[];
};

export function matchesFilmNarration(plan: NarrationPlan, filmId: string, readingIds: readonly string[]) {
  const count = plan.segments.length;
  return plan.filmId === filmId && count > 0 &&
    (plan.streaming ? count < readingIds.length : count === readingIds.length) &&
    plan.segments.every((segment, index) => segment.id === readingIds[index]);
}

export function extendsFilmNarration(previous: NarrationPlan, next: NarrationPlan) {
  return previous.streaming === true && previous.filmId === next.filmId &&
    previous.openingDuration === next.openingDuration && next.segments.length >= previous.segments.length &&
    previous.segments.every((segment, index) => {
      const updated = next.segments[index];
      return updated.id === segment.id && updated.start === segment.start &&
        updated.duration === segment.duration && updated.speechDuration === segment.speechDuration;
    });
}
