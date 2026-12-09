import {
  canCancel,
  lastChangeAt,
  nextStatus,
  statusHistory,
  transitionData,
} from './order-status.js';

const at = (minutes: number) => new Date(Date.UTC(2026, 11, 9, 10, minutes));
const base = {
  createdAt: at(0),
  confirmedAt: null,
  shippedAt: null,
  deliveredAt: null,
  cancelledAt: null,
};

describe('Estados del pedido (spec 009)', () => {
  it('RN-9.1: solo se avanza al siguiente; Entregado y Cancelado son finales', () => {
    expect(nextStatus('PENDING')).toBe('CONFIRMED');
    expect(nextStatus('CONFIRMED')).toBe('SHIPPED');
    expect(nextStatus('SHIPPED')).toBe('DELIVERED');
    expect(nextStatus('DELIVERED')).toBeNull();
    expect(nextStatus('CANCELLED')).toBeNull();
  });

  it('RN-9.2, CA-13: se cancela solo desde Pendiente o Confirmado', () => {
    expect(canCancel('PENDING')).toBe(true);
    expect(canCancel('CONFIRMED')).toBe(true);
    expect(canCancel('SHIPPED')).toBe(false);
    expect(canCancel('DELIVERED')).toBe(false);
    expect(canCancel('CANCELLED')).toBe(false);
  });

  it('RN-9.3: cada cambio guarda su fecha en la columna del estado', () => {
    const now = at(5);
    expect(transitionData('CONFIRMED', now)).toEqual({
      status: 'CONFIRMED',
      confirmedAt: now,
    });
    expect(transitionData('SHIPPED', now)).toEqual({
      status: 'SHIPPED',
      shippedAt: now,
    });
    expect(transitionData('DELIVERED', now)).toEqual({
      status: 'DELIVERED',
      deliveredAt: now,
    });
    expect(transitionData('CANCELLED', now)).toEqual({
      status: 'CANCELLED',
      cancelledAt: now,
    });
  });

  it('CA-7: el historial empieza en Pendiente y sigue el orden de las fechas', () => {
    expect(statusHistory(base)).toEqual([{ status: 'pending', at: at(0) }]);
    const delivered = {
      ...base,
      confirmedAt: at(1),
      shippedAt: at(2),
      deliveredAt: at(3),
    };
    expect(statusHistory(delivered)).toEqual([
      { status: 'pending', at: at(0) },
      { status: 'confirmed', at: at(1) },
      { status: 'shipped', at: at(2) },
      { status: 'delivered', at: at(3) },
    ]);
    expect(lastChangeAt(delivered)).toEqual(at(3));
  });

  it('CA-7: un pedido cancelado después de confirmarse', () => {
    const cancelled = { ...base, confirmedAt: at(1), cancelledAt: at(4) };
    expect(statusHistory(cancelled).map((c) => c.status)).toEqual([
      'pending',
      'confirmed',
      'cancelled',
    ]);
    expect(lastChangeAt(cancelled)).toEqual(at(4));
  });
});
