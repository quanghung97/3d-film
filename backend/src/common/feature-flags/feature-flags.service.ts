import { Injectable } from '@nestjs/common';

@Injectable()
export class FeatureFlagsService {
  private flags: Map<string, boolean> = new Map();

  constructor(env: string) {
    // Initialize with default flags based on environment
    this.flags.set('checkout-v2', env === 'prod');
    this.flags.set('admin-panel', true);
  }

  getFlag(flagName: string): boolean {
    return this.flags.get(flagName) ?? false;
  }

  setFlag(flagName: string, value: boolean): void {
    this.flags.set(flagName, value);
  }

  getAllFlags(): Record<string, boolean> {
    return Object.fromEntries(this.flags);
  }
}
