import { SocialVerifierService } from '@/modules/auth/services/social-verifier.service';
import { JournalPinReauthService } from './services/journal-pin-reauth.service';
import { Module } from '@nestjs/common';
import { MikroOrmModule } from '@mikro-orm/nestjs';

import { SecurityModule } from '@common/security/security.module';
import { userSchema } from '@/modules/users/entities/user.entity';

import { authSessionSchema } from '@/modules/auth/entities/auth-session.entity';
import { journalLeaseSchema } from './entities/journal-lease.entity';
import { JournalLeaseService } from './services/journal-lease.service';
import { calendarDaySchema } from './entities/calendar-day.entity';
import { journalEntrySchema } from './entities/journal-entry.entity';
import { JournalController } from './controllers/journal.controller';
import { JournalService } from './services/journal.service';

/**
 * F04 journal module. Registers its own `calendar_days` / `journal_entries`
 * schemas plus `userSchema` (JournalService reads/writes the USER PIN columns).
 * `SecurityModule` is `@Global()`, imported here only for clarity — it provides
 * `HashService` (bcrypt PIN hashing).
 */
@Module({
  imports: [
    MikroOrmModule.forFeature([
      calendarDaySchema,
      journalEntrySchema,
      journalLeaseSchema,
      authSessionSchema,
      userSchema,
    ]),
    SecurityModule,
  ],
  controllers: [JournalController],
  providers: [
    JournalService,
    JournalLeaseService,
    JournalPinReauthService,
    SocialVerifierService,
  ],
  exports: [JournalService],
})
export class JournalModule {}
