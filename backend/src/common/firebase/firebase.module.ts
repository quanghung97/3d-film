import { Module, Global } from '@nestjs/common';
import { GlobalConfigModule } from '@/config/global-config.module';
import { FirebaseService } from './firebase.service';

@Global()
@Module({
  imports: [GlobalConfigModule],
  providers: [FirebaseService],
  exports: [FirebaseService],
})
export class FirebaseModule {}
