// @ts-nocheck
import { userSchema } from '@/modules/users/entities/user.entity';
import { userOnboardingSchema } from '@/modules/onboarding/entities/user-onboarding.entity';
import { birthDataSchema } from '@/modules/identity/entities/birth-data.entity';
import { interestSchema } from '@/modules/onboarding/entities/interest.entity';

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

  it('maps nullable name provenance as users.name_source', () => {
    const prop = userSchema.properties?.nameSource;

    expect(prop).toBeDefined();
    expect(prop.fieldName).toBe('name_source');
    expect(prop.type).toBe('text');
    expect(prop.nullable).toBe(true);
  });

  it('permits a durable partial onboarding and self birth-data record', () => {
    for (const property of [
      'entryMode',
      'birthTimeKnown',
      'tosAccepted',
      'financeDisclaimerShown',
      'completedAt',
      'profileSubmittedAt',
      'lastSubmittedCheckpoint',
      'readingLengthSubmittedAt',
    ]) {
      expect(userOnboardingSchema.properties?.[property]).toMatchObject({
        nullable: true,
      });
    }

    for (const property of ['birthDate', 'birthCity', 'timezone']) {
      expect(birthDataSchema.properties?.[property]).toMatchObject({
        nullable: true,
      });
    }

    expect(birthDataSchema.properties?.timeVerified).toMatchObject({
      default: false,
    });
  });

  it('keeps one nullable selected interest for the canonical Free-gating flow', () => {
    const selectedInterest = userOnboardingSchema.properties?.selectedInterest;

    expect(selectedInterest).toMatchObject({
      fieldName: 'selected_interest',
      type: 'text',
      nullable: true,
    });

    const compoundUnique = (interestSchema.meta.uniques ?? []).find(
      (candidate) =>
        candidate.name === 'interests_user_id_interest_key_unique',
    );
    expect(compoundUnique).toBeUndefined();

    const lookupIndex = (interestSchema.meta.indexes ?? []).find(
      (candidate) => candidate.name === 'interests_user_id_index',
    );
    expect(lookupIndex).toBeDefined();
  });
});
