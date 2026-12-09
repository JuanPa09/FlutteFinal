import { HttpException, HttpStatus } from '@nestjs/common';

/** Códigos de error estables que la app móvil traduce a mensajes (plan 001 §5.3). */
export type ErrorCode =
  | 'VALIDATION_ERROR'
  | 'EMAIL_TAKEN'
  | 'INVALID_CREDENTIALS'
  | 'ACCOUNT_LOCKED'
  | 'SESSION_EXPIRED'
  | 'FORBIDDEN'
  | 'NOT_FOUND'
  | 'TOO_MANY_REQUESTS'
  | 'INTERNAL_ERROR'
  // Spec 002
  | 'AGENT_NAME_TAKEN'
  | 'AGENT_LIMIT_REACHED'
  | 'AGENT_PUBLISHED'
  | 'SOURCE_LIMIT_REACHED'
  | 'FILE_TOO_LARGE'
  | 'UNSUPPORTED_FILE_TYPE'
  | 'FILE_CONTENT_MISMATCH'
  | 'EMPTY_FILE'
  | 'URL_NOT_ALLOWED'
  | 'URL_ALREADY_ADDED'
  // Spec 003
  | 'SOURCE_NOT_FAILED'
  | 'ANALYSIS_NOT_FAILED'
  // Spec 004
  | 'IMAGE_TOO_LARGE'
  | 'UNSUPPORTED_IMAGE_TYPE'
  | 'IMAGE_UNREADABLE'
  | 'AGENT_NOT_PUBLISHABLE'
  | 'LAST_READY_SOURCE'
  // Spec 006
  | 'REPLY_IN_PROGRESS'
  | 'REPLY_NOT_RETRYABLE'
  | 'DAILY_LIMIT_REACHED'
  | 'NO_KNOWLEDGE'
  // Spec 011
  | 'PRODUCT_NOT_FOUND'
  | 'PRODUCT_NOT_IN_DOCUMENT'
  | 'LAST_PRODUCT'
  // Spec 008
  | 'PROPOSAL_CLOSED'
  | 'PROPOSAL_CHANGED'
  | 'AGENT_NOT_TAKING_ORDERS'
  | 'PENDING_LIMIT'
  // Spec 009
  | 'ORDER_STATUS_CHANGED';

export interface ErrorBody {
  code: ErrorCode;
  message: string;
  details: Record<string, unknown>;
}

export class AppException extends HttpException {
  constructor(
    readonly code: ErrorCode,
    message: string,
    status: HttpStatus,
    readonly details: Record<string, unknown> = {},
  ) {
    super({ code, message, details } satisfies ErrorBody, status);
  }
}
