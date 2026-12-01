import { HttpStatus } from '@nestjs/common';
import { AppException } from '../core/errors/app-exception.js';

/** Errores de la spec 002 con los textos de la spec. */
export const AgentErrors = {
  /** CA-22: igual si no existe o si es de otro admin. */
  notFound: () =>
    new AppException(
      'NOT_FOUND',
      'No encontramos este agente',
      HttpStatus.NOT_FOUND,
    ),
  sourceNotFound: () =>
    new AppException(
      'NOT_FOUND',
      'No encontramos esta fuente',
      HttpStatus.NOT_FOUND,
    ),
  nameTaken: () =>
    new AppException(
      'AGENT_NAME_TAKEN',
      'Ya tienes un agente con ese nombre',
      HttpStatus.CONFLICT,
    ),
  agentLimit: (max: number) =>
    new AppException(
      'AGENT_LIMIT_REACHED',
      `Alcanzaste el máximo de ${max} agentes`,
      HttpStatus.CONFLICT,
      { max },
    ),
  published: () =>
    new AppException(
      'AGENT_PUBLISHED',
      'Despublica el agente antes de eliminarlo',
      HttpStatus.CONFLICT,
    ),
  sourceLimit: (max: number) =>
    new AppException(
      'SOURCE_LIMIT_REACHED',
      `Este agente alcanzó el máximo de ${max} fuentes`,
      HttpStatus.CONFLICT,
      { max },
    ),
  fileTooLarge: (maxMb: number) =>
    new AppException(
      'FILE_TOO_LARGE',
      `El archivo supera el máximo de ${maxMb} MB`,
      HttpStatus.PAYLOAD_TOO_LARGE,
      { maxMb },
    ),
  unsupportedFile: () =>
    new AppException(
      'UNSUPPORTED_FILE_TYPE',
      'Formato no permitido. Usa PDF, TXT, Markdown o CSV',
      HttpStatus.UNSUPPORTED_MEDIA_TYPE,
    ),
  contentMismatch: () =>
    new AppException(
      'FILE_CONTENT_MISMATCH',
      'El contenido del archivo no corresponde a su formato',
      HttpStatus.UNPROCESSABLE_ENTITY,
    ),
  emptyFile: () =>
    new AppException(
      'EMPTY_FILE',
      'El archivo está vacío',
      HttpStatus.UNPROCESSABLE_ENTITY,
    ),
  urlNotAllowed: () =>
    new AppException(
      'URL_NOT_ALLOWED',
      'Esta dirección no está permitida',
      HttpStatus.UNPROCESSABLE_ENTITY,
    ),
  invalidUrl: () =>
    new AppException(
      'VALIDATION_ERROR',
      'Hay campos con errores',
      HttpStatus.BAD_REQUEST,
      {
        fields: { url: ['Ingresa una URL válida (https://…)'] },
      },
    ),
  urlAlreadyAdded: () =>
    new AppException(
      'URL_ALREADY_ADDED',
      'Esta URL ya está agregada',
      HttpStatus.CONFLICT,
    ),
};
