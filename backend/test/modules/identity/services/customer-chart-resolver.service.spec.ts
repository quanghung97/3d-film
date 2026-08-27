// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { ConflictException, NotFoundException } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';
import { UniqueConstraintViolationException } from '@mikro-orm/core';

import {
  CustomerChartResolverService,
  assertExactlyOneOwner,
} from '@/modules/identity/services/customer-chart-resolver.service';
import { BirthData } from '@/modules/identity/entities/birth-data.entity';
import { VedicRestClient } from '@/modules/vedic/services/vedic-rest-client.service';

describe('CustomerChartResolverService', () => {
  let service: CustomerChartResolverService;
  let findOne: jest.Mock;
  let create: jest.Mock;
  let persist: jest.Mock;
  let flush: jest.Mock;
  let findOrCreateCustomer: jest.Mock;
  let createChart: jest.Mock;
  let customerExists: jest.Mock;

  beforeEach(async () => {
    findOne = jest.fn();
    create = jest.fn();
    persist = jest.fn();
    flush = jest.fn();
    findOrCreateCustomer = jest.fn();
    createChart = jest.fn();
    customerExists = jest.fn();

    const moduleRef = await Test.createTestingModule({
      providers: [
        CustomerChartResolverService,
        {
          provide: EntityManager,
          useValue: { findOne, create, persist, flush },
        },
        {
          provide: VedicRestClient,
          useValue: { findOrCreateCustomer, createChart, customerExists },
        },
      ],
    }).compile();

    service = moduleRef.get(CustomerChartResolverService);
  });

  describe('getOrHeal', () => {
    it("cache-hit: returns cached customerId/chartId without calling findOrCreateCustomer/createChart when the cached customer is still valid on core-vedic's side", async () => {
      findOne.mockResolvedValue({
        ownerUserId: 'u1',
        customerId: 'cust-1',
        chartId: 'chart-1',
      });
      customerExists.mockResolvedValue(true);

      const result = await service.getOrHeal('u1');

      expect(result).toEqual({ customerId: 'cust-1', chartId: 'chart-1' });
      expect(customerExists).toHaveBeenCalledWith('cust-1');
      expect(findOrCreateCustomer).not.toHaveBeenCalled();
      expect(createChart).not.toHaveBeenCalled();
    });

    it('cache-heal: customerExists false recreates the customer via VedicRestClient.findOrCreateCustomer and caches the new id', async () => {
      const birthData = {
        ownerUserId: 'u1',
        customerId: 'stale-cust',
        chartId: 'chart-1',
      };
      findOne.mockResolvedValue(birthData);
      customerExists.mockResolvedValue(false);
      findOrCreateCustomer.mockResolvedValue('cust-new');
      flush.mockResolvedValue(undefined);

      const result = await service.getOrHeal('u1');

      expect(customerExists).toHaveBeenCalledWith('stale-cust');
      expect(findOrCreateCustomer).toHaveBeenCalled();
      expect(birthData.customerId).toBe('cust-new');
      expect(flush).toHaveBeenCalled();
      expect(result).toEqual({ customerId: 'cust-new', chartId: 'chart-1' });
    });

    it('throws NotFoundException when no BirthData row exists for the user', async () => {
      findOne.mockResolvedValue(null);

      await expect(service.getOrHeal('unknown-user')).rejects.toBeInstanceOf(
        NotFoundException,
      );
    });

    it('propagates a non-404 customerExists failure (e.g. 5xx/network) instead of self-healing', async () => {
      findOne.mockResolvedValue({
        ownerUserId: 'u1',
        customerId: 'cust-1',
        chartId: 'chart-1',
      });
      const upstreamError = new Error('core-vedic 503');
      customerExists.mockRejectedValue(upstreamError);

      await expect(service.getOrHeal('u1')).rejects.toBe(upstreamError);
      expect(findOrCreateCustomer).not.toHaveBeenCalled();
    });
  });

  describe('assertExactlyOneOwner (XOR constraint)', () => {
    it('does not throw when exactly ownerUserId is set', () => {
      expect(() => assertExactlyOneOwner('user-1', undefined)).not.toThrow();
    });

    it('does not throw when exactly ownerProfileId is set', () => {
      expect(() => assertExactlyOneOwner(undefined, 'profile-1')).not.toThrow();
    });

    it('throws when both ownerUserId and ownerProfileId are set', () => {
      expect(() => assertExactlyOneOwner('user-1', 'profile-1')).toThrow();
    });

    it('throws when neither ownerUserId nor ownerProfileId is set', () => {
      expect(() => assertExactlyOneOwner(undefined, undefined)).toThrow();
    });
  });

  describe('bootstrap', () => {
    it('creates the customer + chart via VedicRestClient and persists BirthData with both ids cached', async () => {
      findOrCreateCustomer.mockResolvedValue('cust-1');
      createChart.mockResolvedValue({
        id: 'chart-1',
        result: { planets: ['Sun', 'Moon'] },
      });
      const created = { id: 'bd-1' };
      create.mockReturnValue(created);
      flush.mockResolvedValue(undefined);

      const result = await service.bootstrap('u1', {
        name: 'Alice',
        gender: 'female',
        birthDate: '1990-01-01',
        birthTime: '10:00:00',
        birthCity: 'Hanoi',
        timezone: 'Asia/Ho_Chi_Minh',
      });

      expect(findOrCreateCustomer).toHaveBeenCalledWith(
        expect.objectContaining({ name: 'Alice', gender: 'female' }),
      );
      expect(createChart).toHaveBeenCalledWith(
        expect.objectContaining({
          customerId: 'cust-1',
          date: '1990-01-01',
          time: '10:00:00',
          place: 'Hanoi',
        }),
      );
      expect(create).toHaveBeenCalledWith(
        BirthData,
        expect.objectContaining({
          ownerUserId: 'u1',
          customerId: 'cust-1',
          chartId: 'chart-1',
          chartResult: { planets: ['Sun', 'Moon'] },
          // bootstrap() always represents a real, known birth time (PRIN-004),
          // so it must set timeVerified same as updateBirthTime() does.
          timeVerified: true,
        }),
        { partial: true },
      );
      expect(persist).toHaveBeenCalledWith(created);
      expect(flush).toHaveBeenCalled();
      expect(result).toEqual({
        customerId: 'cust-1',
        chartId: 'chart-1',
        chartResult: { planets: ['Sun', 'Moon'] },
      });
    });

    it('returns the winning row instead of leaking UniqueConstraintViolationException on a concurrent double-insert', async () => {
      findOrCreateCustomer.mockResolvedValue('cust-1');
      createChart.mockResolvedValue({ id: 'chart-1', result: {} });
      create.mockReturnValue({ id: 'bd-1' });
      flush.mockRejectedValue(
        new UniqueConstraintViolationException('duplicate'),
      );
      findOne.mockResolvedValue({
        ownerUserId: 'u1',
        customerId: 'winner-cust',
        chartId: 'winner-chart',
      });

      const result = await service.bootstrap('u1', {
        name: 'Alice',
        gender: 'female',
        birthDate: '1990-01-01',
        birthTime: '10:00:00',
        birthCity: 'Hanoi',
        timezone: 'Asia/Ho_Chi_Minh',
      });

      expect(result).toEqual({
        customerId: 'winner-cust',
        chartId: 'winner-chart',
      });
    });

    it('throws ConflictException on a unique violation when the winning row cannot be found', async () => {
      findOrCreateCustomer.mockResolvedValue('cust-1');
      createChart.mockResolvedValue({ id: 'chart-1', result: {} });
      create.mockReturnValue({ id: 'bd-1' });
      flush.mockRejectedValue(
        new UniqueConstraintViolationException('duplicate'),
      );
      findOne.mockResolvedValue(null);

      await expect(
        service.bootstrap('u1', {
          name: 'Alice',
          gender: 'female',
          birthDate: '1990-01-01',
          birthTime: '10:00:00',
          birthCity: 'Hanoi',
          timezone: 'Asia/Ho_Chi_Minh',
        }),
      ).rejects.toBeInstanceOf(ConflictException);
    });
  });

  describe('updateBirthTime', () => {
    it('re-creates the chart via VedicRestClient.createChart and stores the new chartId', async () => {
      const birthData = {
        ownerUserId: 'u1',
        customerId: 'cust-1',
        chartId: 'old-chart',
        birthDate: '1990-01-01',
        birthCity: 'Hanoi',
        timezone: 'Asia/Ho_Chi_Minh',
      };
      findOne.mockResolvedValue(birthData);
      createChart.mockResolvedValue({
        id: 'new-chart',
        result: { planets: ['Mars'] },
      });
      flush.mockResolvedValue(undefined);

      const result = await service.updateBirthTime('u1', {
        birthTime: '11:30:00',
        gender: 'female',
      });

      expect(createChart).toHaveBeenCalledWith(
        expect.objectContaining({
          customerId: 'cust-1',
          date: '1990-01-01',
          time: '11:30:00',
          place: 'Hanoi',
        }),
      );
      expect(birthData.chartId).toBe('new-chart');
      expect(birthData.chartResult).toEqual({ planets: ['Mars'] });
      expect(birthData.birthTime).toBe('11:30:00');
      expect(birthData.timeVerified).toBe(true);
      expect(flush).toHaveBeenCalled();
      expect(result).toEqual({
        customerId: 'cust-1',
        chartId: 'new-chart',
        chartResult: { planets: ['Mars'] },
      });
    });

    it('throws NotFoundException when no BirthData row exists for the user', async () => {
      findOne.mockResolvedValue(null);

      await expect(
        service.updateBirthTime('unknown-user', {
          birthTime: '11:30:00',
          gender: 'female',
        }),
      ).rejects.toBeInstanceOf(NotFoundException);
    });

    it('self-heals a missing customerId (birth_time_known=false at onboarding) via findOrCreateCustomer before creating the chart', async () => {
      const birthData = {
        ownerUserId: 'u1',
        customerId: undefined,
        chartId: undefined,
        birthDate: '1990-01-01',
        birthCity: 'Hanoi',
        timezone: 'Asia/Ho_Chi_Minh',
      };
      findOne.mockResolvedValue(birthData);
      findOrCreateCustomer.mockResolvedValue('cust-new');
      createChart.mockResolvedValue({ id: 'new-chart', result: {} });
      flush.mockResolvedValue(undefined);

      const result = await service.updateBirthTime('u1', {
        birthTime: '21:30:00',
        gender: 'female',
      });

      expect(findOrCreateCustomer).toHaveBeenCalledWith({ name: 'u1' });
      expect(createChart).toHaveBeenCalledWith(
        expect.objectContaining({ customerId: 'cust-new', time: '21:30:00' }),
      );
      expect(birthData.customerId).toBe('cust-new');
      expect(result).toEqual({
        customerId: 'cust-new',
        chartId: 'new-chart',
        chartResult: {},
      });
    });
  });
});
