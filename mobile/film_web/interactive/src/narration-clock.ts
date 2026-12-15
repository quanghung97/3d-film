/** Corrections larger than this are seeks or stalls and apply immediately. */
const SNAP_SECONDS = 0.25;
/** Fraction of the remaining drift absorbed per second while playing. */
const CORRECTION_PER_SECOND = 2.5;
/** The film clock may run at most this much faster or slower than the audio while catching up. */
const MAX_SPEED_CHANGE = 0.12;

/**
 * Film time derived from the native narration player's position ticks.
 *
 * Native ticks arrive every ~120 ms with timing jitter. Extrapolating from the latest tick makes the film clock
 * jump back and forth by tens of milliseconds, which shows as camera judder. This clock instead advances
 * smoothly at the playback rate and steers gently toward the reported position, never moving backwards.
 */
export class NarrationClock {
  private target = 0;
  private targetAt = 0;
  private value = 0;
  private valueAt = 0;
  private rate = 1;
  private playing = false;

  sync(seconds: number, playing: boolean, rate: number, now: number) {
    const current = this.read(now);
    this.target = seconds;
    this.targetAt = now;
    this.rate = rate;
    const snap = !playing || !this.playing || Math.abs(seconds - current) > SNAP_SECONDS;
    this.playing = playing;
    if (snap) {
      this.value = seconds;
      this.valueAt = now;
    }
  }

  read(now: number) {
    if (!this.playing) return this.value;
    const elapsed = Math.max(0, (now - this.valueAt) / 1000);
    if (elapsed === 0) return this.value;
    const expected = this.target + (now - this.targetAt) / 1000 * this.rate;
    const drift = expected - (this.value + elapsed * this.rate);
    const correction = drift * Math.min(1, elapsed * CORRECTION_PER_SECOND);
    const limit = elapsed * this.rate * MAX_SPEED_CHANGE;
    const step = elapsed * this.rate + Math.max(-limit, Math.min(limit, correction));
    this.value += Math.max(0, step);
    this.valueAt = now;
    return this.value;
  }
}
