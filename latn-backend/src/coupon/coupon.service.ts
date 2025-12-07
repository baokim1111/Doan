import { Injectable, NotFoundException, BadRequestException } from '@nestjs/common';
import { PrismaService } from '../config/prisma.service';

@Injectable()
export class CouponService {
  constructor(private prisma: PrismaService) {}

  // ================== AUTO UPDATE STATUS ==================
  private async autoExpire() {
    const now = new Date();

    const list = await this.prisma.coupon.findMany({
      where: { status: 'ACTIVE' },
    });

    const expired = list.filter(
      (c) => c.endAt && new Date(c.endAt) < now
    );

    for (const c of expired) {
      await this.prisma.coupon.update({
        where: { code: c.code },
        data: { status: 'EXPIRED' },
      });
    }
  }

  // ================== VALIDATE DATE ==================
  private validateDate(startAt?: any, endAt?: any) {
    if (startAt && endAt) {
      const start = new Date(startAt);
      const end = new Date(endAt);

      if (start > end) {
        throw new BadRequestException(
          'Ngày bắt đầu không được lớn hơn ngày kết thúc.'
        );
      }
    }
  }

  // ================== LIST ==================
  async list() {
    await this.autoExpire();

    return this.prisma.coupon.findMany({
      orderBy: { code: 'asc' },
    });
  }

  // ================== GET BY CODE ==================
  async getByCode(code: string) {
    await this.autoExpire();

    const found = await this.prisma.coupon.findUnique({ where: { code } });
    if (!found) throw new NotFoundException('Không tìm thấy coupon');
    return found;
  }

  // ================== CREATE ==================
  create(data: any) {
    this.validateDate(data.startAt, data.endAt);

    const payload = {
      ...data,
      value: Number(data.value),
      minOrderTotal: data.minOrderTotal ? Number(data.minOrderTotal) : null,
      maxUses: data.maxUses ? Number(data.maxUses) : null,
      userLimit: data.userLimit ? Number(data.userLimit) : null,
      startAt: data.startAt ? new Date(data.startAt) : null,
      endAt: data.endAt ? new Date(data.endAt) : null,
    };

    return this.prisma.coupon.create({ data: payload });
  }

  // ================== UPDATE ==================
  update(code: string, data: any) {
    this.validateDate(data.startAt, data.endAt);

    const payload = {
      ...data,
      value: Number(data.value),
      minOrderTotal: data.minOrderTotal ? Number(data.minOrderTotal) : null,
      maxUses: data.maxUses ? Number(data.maxUses) : null,
      userLimit: data.userLimit ? Number(data.userLimit) : null,
      startAt: data.startAt ? new Date(data.startAt) : null,
      endAt: data.endAt ? new Date(data.endAt) : null,
    };

    return this.prisma.coupon.update({ where: { code }, data: payload });
  }

  // ================== DELETE ==================
  remove(code: string) {
    return this.prisma.coupon.delete({ where: { code } });
  }
}
