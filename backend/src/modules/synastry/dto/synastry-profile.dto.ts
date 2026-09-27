import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { SynastryProfile } from '../entities/synastry-profile.entity';
import { SynastryAstrologyMode, SynastryProfileStatus } from '../enums';

/** Full partner profile representation (no edit/delete routes exist). */
export class SynastryProfileDto {
  @ApiProperty()
  id!: string;

  @ApiProperty()
  name!: string;

  @ApiProperty()
  birthDate!: string;

  @ApiProperty()
  birthTime!: string;

  @ApiProperty()
  birthCity!: string;

  @ApiProperty()
  timezone!: string;

  @ApiProperty()
  latitude!: number;

  @ApiProperty()
  longitude!: number;

  @ApiProperty()
  gender!: string;

  @ApiPropertyOptional()
  sexualOrientation?: string;

  @ApiProperty({
    enum: SynastryProfileStatus,
    description: 'Persisted profile lifecycle; clients reject unknown values.',
  })
  status!: SynastryProfileStatus;

  @ApiProperty({ enum: SynastryAstrologyMode })
  astrologyMode!: SynastryAstrologyMode;

  @ApiProperty()
  createdAt!: Date;

  static fromEntity(p: SynastryProfile): SynastryProfileDto {
    const d = new SynastryProfileDto();
    d.id = p.id;
    d.name = p.name;
    d.birthDate = p.birthDate;
    d.birthTime = p.birthTime;
    d.birthCity = p.birthCity;
    d.timezone = p.timezone;
    d.latitude = p.latitude!;
    d.longitude = p.longitude!;
    d.gender = p.gender;
    d.sexualOrientation = p.sexualOrientation;
    d.status = p.status;
    d.astrologyMode = p.astrologyMode;
    d.createdAt = p.createdAt;
    return d;
  }
}
