import { Role, User } from '../generated/prisma/client.js';

export interface PublicUser {
  id: string;
  email: string;
  fullName: string;
  role: Role;
  businessName: string | null;
}

export interface AuthTokens {
  accessToken: string;
  refreshToken: string;
}

export interface AuthResponse extends AuthTokens {
  user: PublicUser;
}

export interface AccessTokenPayload {
  sub: string;
  role: Role;
}

/** Nunca expone passwordHash ni datos internos de bloqueo. */
export function toPublicUser(user: User): PublicUser {
  return {
    id: user.id,
    email: user.email,
    fullName: user.fullName,
    role: user.role,
    businessName: user.businessName,
  };
}
