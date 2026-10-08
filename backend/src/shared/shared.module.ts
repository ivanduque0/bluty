import { Global, Module } from '@nestjs/common';
import { Clock } from './application/ports/clock.js';
import { SystemClock } from './infrastructure/system-clock.js';

/** Cross-feature ports and their adapters, available to every module. */
@Global()
@Module({
  providers: [{ provide: Clock, useClass: SystemClock }],
  exports: [Clock],
})
export class SharedModule {}
