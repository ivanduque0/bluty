import { Controller, Get } from '@nestjs/common';

@Controller('health')
export class HealthController {
  /** Liveness check: returns 200 while the process is up. */
  @Get()
  check(): { status: 'ok' } {
    return { status: 'ok' };
  }
}
