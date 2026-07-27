import path from 'node:path';
import { Module } from '@nestjs/common';
import {
  AcceptLanguageResolver,
  I18nModule as NestI18nModule,
} from 'nestjs-i18n';
import { UserLanguageResolver } from '@common/i18n/user-language.resolver';

// __dirname is undefined in ts-jest ESM mode. Provide a fallback via process.cwd()
// so the i18n loader finds translation files relative to the project root.
// In production (CJS build), __dirname resolves to the compiled dist/i18n/ dir.
const i18nPath =
  typeof __dirname !== 'undefined'
    ? path.join(__dirname, '/')
    : path.join(process.cwd(), 'src', 'i18n', '/');

@Module({
  imports: [
    NestI18nModule.forRoot({
      fallbackLanguage: 'en',
      loaderOptions: {
        path: i18nPath,
        watch: process.env.NODE_ENV !== 'production',
      },
      resolvers: [UserLanguageResolver, AcceptLanguageResolver],
    }),
  ],
  exports: [NestI18nModule],
})
export class I18nModule {}
