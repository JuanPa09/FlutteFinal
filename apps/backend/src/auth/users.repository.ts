import { Injectable } from '@nestjs/common';
import { Role, User } from '../generated/prisma/client.js';
import { PrismaService } from '../core/prisma/prisma.service.js';

export interface CreateUserData {
  email: string;
  passwordHash: string;
  fullName: string;
  role: Role;
  businessName: string | null;
}

/** Normaliza el correo: sin espacios y en minúsculas (RN-1.1). */
export function normalizeEmail(email: string): string {
  return email.trim().toLowerCase();
}

@Injectable()
export class UsersRepository {
  constructor(private readonly prisma: PrismaService) {}

  findByEmail(email: string): Promise<User | null> {
    return this.prisma.user.findUnique({
      where: { email: normalizeEmail(email) },
    });
  }

  findById(id: string): Promise<User | null> {
    return this.prisma.user.findUnique({ where: { id } });
  }

  create(data: CreateUserData): Promise<User> {
    return this.prisma.user.create({
      data: { ...data, email: normalizeEmail(data.email) },
    });
  }

  updateLoginAttempts(
    id: string,
    failedLoginAttempts: number,
    lockedUntil: Date | null,
  ): Promise<User> {
    return this.prisma.user.update({
      where: { id },
      data: { failedLoginAttempts, lockedUntil },
    });
  }
}
