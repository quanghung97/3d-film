// import { Injectable, NestMiddleware } from '@nestjs/common';
// import { Request, Response, NextFunction } from 'express';
// import { EntityManager } from '@mikro-orm/core';

// @Injectable()
// export class TenantMiddleware implements NestMiddleware {
//   constructor(private readonly em: EntityManager) {}

//   use(req: Request, res: Response, next: NextFunction) {
//     const tenantId = req.headers['x-tenant-id'] as string;

//     if (tenantId) {
//       // The em injected here is automatically a contextual fork created by MikroOrmModule
//       // for the current HTTP request.
//       // We set the schema dynamically so that all queries without a specific schema
//       // will default to this tenant's schema.
//       this.em.schema = `tenant_${tenantId}`;
//     }

//     next();
//   }
// }
