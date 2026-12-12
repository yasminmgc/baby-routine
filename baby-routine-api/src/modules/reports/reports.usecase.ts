import { PrismaClient } from '@prisma/client';
import { AppError } from '../../shared/errors/AppError';
import * as babiesRepository from '../babies/babies.repository';

const prisma = new PrismaClient();

interface DateRange {
  startDate?: string;
  endDate?: string;
}

function buildDateFilter(range: DateRange) {
  const occurredAt: Record<string, Date> = {};
  if (range.startDate) {
    // Start of day in UTC
    occurredAt.gte = new Date(range.startDate + 'T00:00:00.000Z');
  }
  if (range.endDate) {
    // End of day in UTC
    occurredAt.lte = new Date(range.endDate + 'T23:59:59.999Z');
  }
  return Object.keys(occurredAt).length > 0 ? occurredAt : undefined;
}

function buildMeasuredAtFilter(range: DateRange) {
  const measuredAt: Record<string, Date> = {};
  if (range.startDate) {
    measuredAt.gte = new Date(range.startDate + 'T00:00:00.000Z');
  }
  if (range.endDate) {
    measuredAt.lte = new Date(range.endDate + 'T23:59:59.999Z');
  }
  return Object.keys(measuredAt).length > 0 ? measuredAt : undefined;
}

function formatDate(date: Date): string {
  return date.toISOString().slice(0, 10);
}

export class SleepReportUseCase {
  async execute(babyId: string, userId: string, range: DateRange) {
    const caregiver = await babiesRepository.findCaregiver(babyId, userId);
    if (!caregiver) {
      throw new AppError('Access denied', 403, 'FORBIDDEN');
    }

    const occurredAtFilter = buildDateFilter(range);

    const events = await prisma.routineEvent.findMany({
      where: {
        babyId,
        eventType: 'sleep',
        ...(occurredAtFilter ? { occurredAt: occurredAtFilter as any } : {}),
      },
      orderBy: { occurredAt: 'asc' },
    });

    // Group by date and sum duration
    const dailyTotals: Record<string, number> = {};

    for (const event of events) {
      if (!event.occurredAt) continue;
      const date = formatDate(event.occurredAt);
      const details = event.details as Record<string, unknown> | null;
      const durationMin = details?.durationMin as number | undefined;
      if (durationMin && typeof durationMin === 'number') {
        dailyTotals[date] = (dailyTotals[date] || 0) + durationMin;
      }
    }

    return Object.entries(dailyTotals)
      .map(([date, totalDurationMin]) => ({ date, totalDurationMin }))
      .sort((a, b) => a.date.localeCompare(b.date));
  }
}

export class FeedingReportUseCase {
  async execute(babyId: string, userId: string, range: DateRange) {
    const caregiver = await babiesRepository.findCaregiver(babyId, userId);
    if (!caregiver) {
      throw new AppError('Access denied', 403, 'FORBIDDEN');
    }

    const occurredAtFilter = buildDateFilter(range);

    const events = await prisma.routineEvent.findMany({
      where: {
        babyId,
        eventType: 'feeding',
        ...(occurredAtFilter ? { occurredAt: occurredAtFilter as any } : {}),
      },
      orderBy: { occurredAt: 'asc' },
    });

    // Group by date and count by feeding type
    const dailyCounts: Record<string, { bottle: number; breast: number; solids: number }> = {};

    for (const event of events) {
      if (!event.occurredAt) continue;
      const date = formatDate(event.occurredAt);
      const details = event.details as Record<string, unknown> | null;
      const feedingType = (details?.feedingType as string) || 'other';

      if (!dailyCounts[date]) {
        dailyCounts[date] = { bottle: 0, breast: 0, solids: 0 };
      }

      if (feedingType === 'bottle') dailyCounts[date].bottle++;
      else if (feedingType === 'breast') dailyCounts[date].breast++;
      else if (feedingType === 'solids') dailyCounts[date].solids++;
    }

    return Object.entries(dailyCounts)
      .map(([date, counts]) => ({ date, ...counts }))
      .sort((a, b) => a.date.localeCompare(b.date));
  }
}

export class DiapersReportUseCase {
  async execute(babyId: string, userId: string, range: DateRange) {
    const caregiver = await babiesRepository.findCaregiver(babyId, userId);
    if (!caregiver) {
      throw new AppError('Access denied', 403, 'FORBIDDEN');
    }

    const occurredAtFilter = buildDateFilter(range);

    const events = await prisma.routineEvent.findMany({
      where: {
        babyId,
        eventType: 'diaper',
        ...(occurredAtFilter ? { occurredAt: occurredAtFilter as any } : {}),
      },
      orderBy: { occurredAt: 'asc' },
    });

    // Group by date and count by type
    const dailyCounts: Record<string, { pee: number; poop: number; both: number }> = {};

    for (const event of events) {
      if (!event.occurredAt) continue;
      const date = formatDate(event.occurredAt);
      const details = event.details as Record<string, unknown> | null;
      const type = (details?.type as string) || 'other';

      if (!dailyCounts[date]) {
        dailyCounts[date] = { pee: 0, poop: 0, both: 0 };
      }

      if (type === 'pee') dailyCounts[date].pee++;
      else if (type === 'poop') dailyCounts[date].poop++;
      else if (type === 'both') dailyCounts[date].both++;
    }

    return Object.entries(dailyCounts)
      .map(([date, counts]) => ({ date, ...counts }))
      .sort((a, b) => a.date.localeCompare(b.date));
  }
}

export class GrowthReportUseCase {
  async execute(babyId: string, userId: string, range: DateRange) {
    const caregiver = await babiesRepository.findCaregiver(babyId, userId);
    if (!caregiver) {
      throw new AppError('Access denied', 403, 'FORBIDDEN');
    }

    const measuredAtFilter = buildMeasuredAtFilter(range);

    const measurements = await prisma.growthMeasurement.findMany({
      where: {
        babyId,
        ...(measuredAtFilter ? { measuredAt: measuredAtFilter as any } : {}),
      },
      orderBy: { measuredAt: 'asc' },
    });

    return measurements.map((m) => ({
      id: m.id,
      date: formatDate(m.measuredAt),
      weightKg: m.weightKg ? Number(m.weightKg) : null,
      heightCm: m.heightCm ? Number(m.heightCm) : null,
      headCircumferenceCm: m.headCircumferenceCm ? Number(m.headCircumferenceCm) : null,
      notes: m.notes,
    }));
  }
}

export class MedicationReportUseCase {
  async execute(babyId: string, userId: string, range: DateRange) {
    const caregiver = await babiesRepository.findCaregiver(babyId, userId);
    if (!caregiver) {
      throw new AppError('Access denied', 403, 'FORBIDDEN');
    }

    const occurredAtFilter = buildDateFilter(range);

    const events = await prisma.routineEvent.findMany({
      where: {
        babyId,
        eventType: 'medication',
        ...(occurredAtFilter ? { occurredAt: occurredAtFilter as any } : {}),
      },
      orderBy: { occurredAt: 'desc' },
    });

    return events.map((event) => {
      const details = event.details as Record<string, unknown> | null;
      return {
        id: event.id,
        date: event.occurredAt ? formatDate(event.occurredAt) : null,
        medicationName: (details?.medicationName as string) || null,
        dose: (details?.dose as string) || null,
        reason: (details?.reason as string) || null,
        notes: event.notes,
      };
    });
  }
}

/**
 * Generate time slots for a routine throughout the day.
 * If intervalMinutes is set, expands from defaultStartTime repeating every interval until end of day.
 * Otherwise returns a single slot with the defaultStartTime.
 */
function generateTimeSlots(
  defaultStartTime: string | null,
  intervalMinutes: number | null,
): string[] {
  const startTime = defaultStartTime || '08:00';
  const [startH, startM] = startTime.split(':').map(Number);
  let currentMinutes = startH * 60 + startM;

  if (!intervalMinutes || intervalMinutes <= 0) {
    return [startTime];
  }

  const slots: string[] = [];
  const endOfDay = 24 * 60; // midnight

  while (currentMinutes < endOfDay) {
    const h = Math.floor(currentMinutes / 60);
    const m = currentMinutes % 60;
    slots.push(`${String(h).padStart(2, '0')}:${String(m).padStart(2, '0')}`);
    currentMinutes += intervalMinutes;
  }

  return slots.length > 0 ? slots : [startTime];
}

export class ChecklistUseCase {
  async execute(babyId: string, userId: string, date?: string) {
    const caregiver = await babiesRepository.findCaregiver(babyId, userId);
    if (!caregiver) {
      throw new AppError('Access denied', 403, 'FORBIDDEN');
    }

    const targetDate = date || formatDate(new Date());
    const dayStart = new Date(targetDate + 'T00:00:00.000Z');
    const dayEnd = new Date(targetDate + 'T23:59:59.999Z');

    // Get active routines for this baby
    const routines = await prisma.routine.findMany({
      where: { babyId, active: true },
      orderBy: { createdAt: 'asc' },
    });

    // Get events that occurred or are scheduled on the target date
    const events = await prisma.routineEvent.findMany({
      where: {
        babyId,
        OR: [
          {
            occurredAt: {
              gte: dayStart,
              lte: dayEnd,
            },
          },
          {
            scheduledAt: {
              gte: dayStart,
              lte: dayEnd,
            },
            occurredAt: null,
          },
        ],
      },
      orderBy: { occurredAt: 'asc' },
    });

    // Build checklist items from routines, expanding intervals into multiple slots
    const routineItems: Array<{
      type: 'routine';
      routineId: string;
      activityType: string;
      scheduledTime: string | null;
      status: string;
      eventId: string | null;
    }> = [];

    for (const routine of routines) {
      const slots = generateTimeSlots(
        routine.defaultStartTime,
        routine.intervalMinutes,
      );

      // Get all events for this routine on the target date
      const routineEvents = events.filter(
        (e) => e.routineId === routine.id
      );

      for (let i = 0; i < slots.length; i++) {
        const slot = slots[i];
        // Match event to this specific slot by checking closest scheduled time
        const matchingEvent = routineEvents[i] || null;

        routineItems.push({
          type: 'routine' as const,
          routineId: routine.id,
          activityType: routine.activityType,
          scheduledTime: slot,
          status: matchingEvent ? matchingEvent.status : 'pending',
          eventId: matchingEvent?.id || null,
        });
      }
    }

    // Include events that aren't tied to a routine
    const orphanEventItems = events
      .filter((e) => !e.routineId)
      .map((event) => {
        // Extract HH:mm from scheduledAt for pending scheduled events
        let scheduledTime: string | null = null;
        if (event.scheduledAt) {
          const d = new Date(event.scheduledAt);
          scheduledTime = `${String(d.getUTCHours()).padStart(2, '0')}:${String(d.getUTCMinutes()).padStart(2, '0')}`;
        }

        return {
          type: 'event' as const,
          eventId: event.id,
          eventType: event.eventType,
          occurredAt: event.occurredAt,
          scheduledTime,
          status: event.status,
          notes: event.notes,
        };
      });

    return {
      date: targetDate,
      items: [...routineItems, ...orphanEventItems],
    };
  }
}
