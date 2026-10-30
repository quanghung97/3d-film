// @ts-nocheck
import { SynastryProfileDto } from '@/modules/synastry/dto/synastry-profile.dto';
import { DECORATORS } from '@nestjs/swagger';

describe('SynastryProfileDto', () => {
  it('documents fail-fast profile status compatibility', () => {
    expect(
      Reflect.getMetadata(
        DECORATORS.API_MODEL_PROPERTIES,
        SynastryProfileDto.prototype,
        'status',
      ),
    ).toEqual(
      expect.objectContaining({
        description: expect.stringContaining('reject'),
      }),
    );
  });
  it('exposes the astrologyMode a profile was captured under', () => {
    const dto = SynastryProfileDto.fromEntity({
      id: 'p1',
      name: 'Anjali',
      birthDate: '1992-04-18',
      birthTime: '07:30:00',
      birthCity: 'Hanoi',
      timezone: 'Asia/Ho_Chi_Minh',
      latitude: 21.0285,
      longitude: 105.8542,
      gender: 'other',
      sexualOrientation: 'other',
      status: 'active',
      astrologyMode: 'vedic',
      createdAt: new Date(),
    });

    expect(dto.astrologyMode).toBe('vedic');
    expect(dto).not.toHaveProperty('sexualOrientation');
    expect(JSON.parse(JSON.stringify(dto))).not.toHaveProperty(
      'sexualOrientation',
    );
    expect(
      Reflect.getMetadata(
        DECORATORS.API_MODEL_PROPERTIES_ARRAY,
        SynastryProfileDto.prototype,
      ),
    ).not.toContain(':sexualOrientation');
  });
});
