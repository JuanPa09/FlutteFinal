import { SetMetadata } from '@nestjs/common';
import { Role } from '../../generated/prisma/enums.js';

export const ROLES_KEY = 'roles';

/** Restringe una ruta a uno o más roles (CA-14). Sin @Roles basta con tener sesión. */
export const Roles = (...roles: Role[]) => SetMetadata(ROLES_KEY, roles);
