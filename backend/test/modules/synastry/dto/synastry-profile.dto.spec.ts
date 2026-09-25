// @ts-nocheck
import { SynastryProfileDto } from '@/modules/synastry/dto/synastry-profile.dto';

describe('SynastryProfileDto', () => {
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
      gender: 'female',
      sexualOrientation: undefined,
      status: 'active',
      astrologyMode: 'vedic',
      createdAt: new Date(),
    });

    expect(dto.astrologyMode).toBe('vedic');
  });
});
