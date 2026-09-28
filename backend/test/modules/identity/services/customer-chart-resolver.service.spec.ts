// @ts-nocheck
import { jest } from '@jest/globals';
import { Test } from '@nestjs/testing';
import { BadRequestException, NotFoundException } from '@nestjs/common';
import { EntityManager } from '@mikro-orm/postgresql';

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
    it('creates the customer + chart via VedicRestClient and returns the ref without mutating BirthData', async () => {
      findOrCreateCustomer.mockResolvedValue('cust-1');
      createChart.mockResolvedValue({
        id: 'chart-1',
        result: { planets: ['Sun', 'Moon'] },
      });
      const birthData = {
        ownerUserId: 'u1',
        birthDate: '1980-01-01',
        birthTime: '08:00:00',
        birthCity: 'Old City',
        timezone: 'UTC',
        customerId: 'old-customer',
        chartId: 'old-chart',
        chartResult: { planets: ['Mars'] },
        timeVerified: false,
      };
      findOne.mockResolvedValue(birthData);

      const result = await service.bootstrap('u1', {
        name: 'Alice',
        gender: 'female',
        mode: 'western',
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
          mode: 'western',
        }),
      );
      expect(findOne).not.toHaveBeenCalled();
      expect(create).not.toHaveBeenCalled();
      expect(persist).not.toHaveBeenCalled();
      expect(flush).not.toHaveBeenCalled();
      expect(birthData).toEqual({
        ownerUserId: 'u1',
        birthDate: '1980-01-01',
        birthTime: '08:00:00',
        birthCity: 'Old City',
        timezone: 'UTC',
        customerId: 'old-customer',
        chartId: 'old-chart',
        chartResult: { planets: ['Mars'] },
        timeVerified: false,
      });
      expect(result).toEqual({
        customerId: 'cust-1',
        chartId: 'chart-1',
        chartResult: { planets: ['Sun', 'Moon'] },
      });
    });
  });

  describe('updateBirthTime', () => {
    it('rejects an incomplete partial BirthData row before creating a chart', async () => {
      findOne.mockResolvedValue({
        ownerUserId: 'u1',
        birthDate: '1990-01-01',
        birthCity: undefined,
        timezone: 'Asia/Ho_Chi_Minh',
      });

      await expect(
        service.updateBirthTime('u1', {
          birthTime: '11:30:00',
          gender: 'female',
          mode: 'western',
        }),
      ).rejects.toBeInstanceOf(BadRequestException);

      expect(findOrCreateCustomer).not.toHaveBeenCalled();
      expect(createChart).not.toHaveBeenCalled();
    });

    it('re-creates the chart via VedicRestClient.createChart and stores the new chartId', async () => {
      const birthData = {
        ownerUserId: 'u1',
        customerId: 'cust-1',
        chartId: 'old-chart',
        birthDate: '1990-01-01',
        birthCity: 'Hanoi',
        timezone: 'Asia/Ho_Chi_Minh',
        latitude: 21.0285,
        longitude: 105.8542,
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
        mode: 'western',
      });

      expect(createChart).toHaveBeenCalledWith(
        expect.objectContaining({
          customerId: 'cust-1',
          date: '1990-01-01',
          time: '11:30:00',
          place: 'Hanoi',
          mode: 'western',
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
          mode: 'western',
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
        latitude: 21.0285,
        longitude: 105.8542,
      };
      findOne.mockResolvedValue(birthData);
      findOrCreateCustomer.mockResolvedValue('cust-new');
      createChart.mockResolvedValue({ id: 'new-chart', result: {} });
      flush.mockResolvedValue(undefined);

      const result = await service.updateBirthTime('u1', {
        birthTime: '21:30:00',
        gender: 'female',
        mode: 'western',
      });

      expect(findOrCreateCustomer).toHaveBeenCalledWith({ name: 'u1' });
      expect(createChart).toHaveBeenCalledWith(
        expect.objectContaining({
          customerId: 'cust-new',
          time: '21:30:00',
          mode: 'western',
        }),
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
