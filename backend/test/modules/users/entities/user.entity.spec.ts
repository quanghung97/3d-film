// @ts-nocheck
import { userSchema } from '@/modules/users/entities/user.entity';

describe('UserSchema (Wave-2 additive column)', () => {
  it('emits life_map_home_visited with default false', () => {
    const prop = userSchema.properties?.lifeMapHomeVisited;
    expect(prop).toBeDefined();
    expect(prop.fieldName).toBe('life_map_home_visited');
    expect(prop.type).toBe('boolean');
    expect(prop.default).toBe(false);
  });

  it('keeps ahaConsumed unchanged (lower-membership sanity)', () => {
    const prop = userSchema.properties?.ahaConsumed;
    expect(prop.fieldName).toBe('aha_consumed');
    expect(prop.default).toBe(false);
  });
});
