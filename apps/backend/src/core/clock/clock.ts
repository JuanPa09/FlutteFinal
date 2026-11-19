import { Injectable } from '@nestjs/common';

/** Fuente de tiempo inyectable para que los tests no dependan del reloj real. */
export abstract class Clock {
  abstract now(): Date;
}

@Injectable()
export class SystemClock extends Clock {
  now(): Date {
    return new Date();
  }
}
