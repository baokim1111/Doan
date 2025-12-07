/**
 * prisma/seed.ts — Full dataset for Ái Anh Store (72 products)
 * Run: npx prisma migrate reset
 */

import { PrismaClient } from '@prisma/client';
import * as bcrypt from 'bcryptjs';
import { Client as MinioClient } from "minio";

const minio = new MinioClient({
  endPoint: "localhost",
  port: 9000,
  useSSL: false,
  accessKey: process.env.MINIO_ROOT_USER!,
  secretKey: process.env.MINIO_ROOT_PASSWORD!,
});
function normalizeFileBase(productName: string): string {
  return productName
    // xoá các ký tự không an toàn cho tên file
    .replace(/[\/\\:*?"<>|]/g, '')
    // gom nhiều khoảng trắng về 1
    .replace(/\s+/g, ' ')
    .trim();
}

async function resolveImageFromName(productName: string, index: number) {
  const bucket = "latn-images";

  // 🔥 chuẩn hóa tên file từ product.name
  const safeName = normalizeFileBase(productName);

  // tên file = "tên sp đã chuẩn hóa" + số (1..4)
  const base = `${safeName}${index}`;
const extensions = ["png", "jpg", "jpeg", "webp", "avif"];

  for (const ext of extensions) {
    const fileName = `${base}.${ext}`;
    try {
      await minio.statObject(bucket, fileName);
      return `http://localhost:9000/${bucket}/${fileName}`;
    } catch {}
  }

  console.log(`⚠️ Không tìm thấy ảnh cho: ${base} (gốc: ${productName})`);
  return null;
}


async function resolveProductImages(name: string) {
  const imgs = [];

  for (let i = 1; i <= 4; i++) {
    const url = await resolveImageFromName(name, i);
    if (url) imgs.push(url);
  }

  return imgs;
}

const prisma = new PrismaClient();

type SimpleProductConfig = {
  name: string;
  slug: string;
  price: number;
  compareAt: number;
  brandName: string;
  categoryName: string;
  colors: string[];
  sizes: string[];
  images: string[];
  stockOnHand?: number;
  shortDesc?: string;
  longDesc?: string;
};

type TeamConfig = {
  code: string;
  name: string;
  brandName: string;
  bootColors: string[];
  kitColors: string[];
};


const defaultSizes = ['M', 'L', 'XL', 'XXL'];


const clubTeams: TeamConfig[] = [
  { code: 'ARS', name: 'Arsenal', brandName: 'Adidas',
    bootColors: ['Red', 'Gold', 'Navy'],
    kitColors: ['Red', 'Gold', 'Navy'],
  },
  { code: 'CHE', name: 'Chelsea', brandName: 'Nike',
    bootColors: ['Blue', 'White', 'Black'],
    kitColors: ['Blue', 'White', 'Mint'],
  },
  { code: 'LIV', name: 'Liverpool', brandName: 'Adidas',
    bootColors: ['Red', 'White', 'Purple'],
    kitColors: ['Red', 'White', 'Yellow'],
  },
  { code: 'MCI', name: 'Manchester City', brandName: 'Puma',
    bootColors: ['SkyBlue', 'Burgundy', 'Black'],
    kitColors: ['SkyBlue', 'Black', 'NeonGreen'],
  },
  { code: 'MUN', name: 'Manchester United', brandName: 'Adidas',
    bootColors: ['Red', 'White', 'Green'],
    kitColors: ['Red', 'White', 'Black'],
  },
  { code: 'TOT', name: 'Tottenham Hotspur', brandName: 'Nike',
    bootColors: ['White', 'Navy', 'Volt'],
    kitColors: ['White', 'Navy', 'Yellow'],
  },
  { code: 'RMA', name: 'Real Madrid', brandName: 'Adidas',
    bootColors: ['White', 'Purple', 'Gold'],
    kitColors: ['White', 'Purple', 'Black'],
  },
  { code: 'BAR', name: 'Barcelona', brandName: 'Nike',
    bootColors: ['Blue', 'Red', 'Gold'],
    kitColors: ['Blue', 'Red', 'Gold'],
  },
  { code: 'ATM', name: 'Atletico Madrid', brandName: 'Nike',
    bootColors: ['Red', 'Blue', 'Black'],
    kitColors: ['Red', 'Blue', 'Black'],
  },
  { code: 'BAY', name: 'Bayern Munich', brandName: 'Adidas',
    bootColors: ['Red', 'White', 'Black'],
    kitColors: ['Red', 'White', 'Black'],
  },
  { code: 'BVB', name: 'Borussia Dortmund', brandName: 'Puma',
    bootColors: ['Yellow', 'Black', 'White'],
    kitColors: ['Yellow', 'Black', 'Pink'],
  },
  { code: 'LEV', name: 'Bayer Leverkusen', brandName: 'Castore',
    bootColors: ['Black', 'Red', 'Green'],
    kitColors: ['Black', 'Red', 'White'],
  },

  // SERIE A
  { code: 'JUV', name: 'Juventus', brandName: 'Adidas',
    bootColors: ['Black', 'White', 'Gold'],
    kitColors: ['White', 'Black', 'Pink'],
  },
  { code: 'ACM', name: 'AC Milan', brandName: 'Puma',
    bootColors: ['Red', 'Black', 'White'],
    kitColors: ['Red', 'Black', 'White'],
  },
  { code: 'INT', name: 'Inter Milan', brandName: 'Nike',
    bootColors: ['Blue', 'Black', 'White'],
    kitColors: ['Blue', 'Black', 'Orange'],
  },
  { code: 'ROM', name: 'AS Roma', brandName: 'New Balance',
    bootColors: ['Red', 'Yellow', 'Black'],
    kitColors: ['Red', 'Yellow', 'Black'],
  },
  { code: 'LAZ', name: 'Lazio', brandName: 'Kappa',
    bootColors: ['SkyBlue', 'White', 'Navy'],
    kitColors: ['SkyBlue', 'White', 'Black'],
  },
  { code: 'FIO', name: 'Fiorentina', brandName: 'Kappa',
    bootColors: ['Purple', 'Yellow', 'White'],
    kitColors: ['Purple', 'White', 'Gold'],
  },
  { code: 'PAR', name: 'Parma', brandName: 'Puma',
    bootColors: ['White', 'Yellow', 'Blue'],
    kitColors: ['White', 'Yellow', 'Blue'],
  },
];
const nationalTeams: TeamConfig[] = [
  { code: 'ESP', name: 'Spain', brandName: 'Adidas',
    bootColors: ['Red', 'Black', 'Blue'],
    kitColors: ['Red', 'Yellow', 'Blue'],
  },
  { code: 'ARG', name: 'Argentina', brandName: 'Adidas',
    bootColors: ['SkyBlue', 'Purple', 'Black'],
    kitColors: ['SkyBlue', 'DarkBlue', 'Black'],
  },
  { code: 'FRA', name: 'France', brandName: 'Nike',
    bootColors: ['Navy', 'White', 'Red'],
    kitColors: ['Navy', 'White', 'Gold'],
  },
  { code: 'ENG', name: 'England', brandName: 'Nike',
    bootColors: ['White', 'Navy', 'LightBlue'],
    kitColors: ['White', 'Navy', 'Purple'],
  },
  { code: 'BRA', name: 'Brazil', brandName: 'Nike',
    bootColors: ['Yellow', 'Blue', 'Black'],
    kitColors: ['Yellow', 'Blue', 'Green'],
  },
  { code: 'POR', name: 'Portugal', brandName: 'Puma',
    bootColors: ['Red', 'Green', 'Black'],
    kitColors: ['Red', 'Green', 'Black'],
  },
  { code: 'NED', name: 'Netherlands', brandName: 'Nike',
    bootColors: ['Orange', 'Navy', 'White'],
    kitColors: ['Orange', 'White', 'Navy'],
  },
  { code: 'BEL', name: 'Belgium', brandName: 'Adidas',
    bootColors: ['Red', 'Black', 'Yellow'],
    kitColors: ['Red', 'Black', 'Yellow'],
  },
  { code: 'GER', name: 'Germany', brandName: 'Adidas',
    bootColors: ['White', 'Black', 'Green'],
    kitColors: ['White', 'Black', 'Pink'],
  },
  { code: 'CRO', name: 'Croatia', brandName: 'Nike',
    bootColors: ['Red', 'Navy', 'Black'],
    kitColors: ['Red', 'Navy', 'Black'],
  },
];


const slugify = (str: string): string =>
  str
    .toLowerCase()
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/(^-|-$)+/g, '');

const buildSku = (prefix: string, color: string, size: string) =>
  `${prefix}-${color[0].toUpperCase()}-${size}-${Math.random().toString(36).slice(2,6)}`;


/**
 * Sinh danh sách sản phẩm bóng đá (giày + áo đấu) từ danh sách CLB & đội tuyển
 */
function createFootballProducts(): SimpleProductConfig[] {
  const configs: SimpleProductConfig[] = [];

  const bootImages = [
    'https://images.unsplash.com/photo-1600180758890-6d3b5c7a5161?w=800',
    'https://images.unsplash.com/photo-1606813902914-3889e2c342ad?w=800',
    'https://images.unsplash.com/photo-1512374382149-233c42b6a83f?w=800',
    'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=800',
  ];

  const kitImages = [
    'https://images.unsplash.com/photo-1521412644187-c49fa049e84d?w=800',
    'https://images.unsplash.com/photo-1517502884422-41eaead166d4?w=800',
    'https://images.unsplash.com/photo-1605727216804-b9d5cca49826?w=800',
  ];

  let index = 0;

  const allTeams: TeamConfig[] = [...clubTeams, ...nationalTeams];

  for (const team of allTeams) {
    const bootPrice = 2300000 + index * 50000;
    const kitPrice = 1800000 + index * 40000;

    // Giày
    configs.push({
      name: `${team.name} x ${team.brandName} Training Boots`,
      slug: slugify(`${team.name} training boots`),
      price: bootPrice,
      compareAt: bootPrice + 300000,
      brandName: team.brandName,
      categoryName: 'Giày thể thao',
  colors: team.bootColors,   // <── FIX
      sizes: defaultSizes,
      images: [
        bootImages[index % bootImages.length],
        bootImages[(index + 1) % bootImages.length],
      ],
      stockOnHand: 150,
      shortDesc: `Giày bóng đá tập luyện phiên bản ${team.name}.`,
      longDesc: `Mẫu giày bóng đá chính hãng ${team.brandName} dành cho fan ${team.name}, thiết kế hiện đại, hỗ trợ bám sân và di chuyển linh hoạt.`,
    });

    // Áo đấu
    configs.push({
      name: `${team.name} Home Kit 2024`,
      slug: slugify(`${team.name} home kit 2024`),
      price: kitPrice,
      compareAt: kitPrice + 300000,
      brandName: team.brandName,
      categoryName: 'Bộ quần áo thể thao',
  colors: team.kitColors,   // <── FIX
      sizes: defaultSizes,
      images: [
        kitImages[index % kitImages.length],
        kitImages[(index + 1) % kitImages.length],
      ],
      stockOnHand: 150,
      shortDesc: `Áo đấu sân nhà mùa giải 2024 của ${team.name}.`,
      longDesc: `Bộ quần áo thi đấu sân nhà ${team.name} mùa 2024, chất liệu thoáng khí, logo ${team.brandName} chính hãng, phù hợp cả thi đấu lẫn thời trang hằng ngày.`,
    });

    index++;
  }

  return configs;
}

/**
 * Sản phẩm thời trang & LOL – 24 sản phẩm
 */
const fashionAndLolProducts: SimpleProductConfig[] = [
  // BASIC FASHION (12)
  {
    name: 'Áo sơ mi Uniqlo',
    slug: slugify('Áo sơ mi Uniqlo'),
    price: 390000,
    compareAt: 450000,
    brandName: 'Uniqlo',
    categoryName: 'Áo sơ mi',
    colors: ['Black', 'White', 'Blue', 'Beige'],
    sizes: defaultSizes,
    images: [
      'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=600',
      'https://images.unsplash.com/photo-1556906781-9a412961c28c?w=600',
    ],
    stockOnHand: 120,
  },
  {
    name: 'Quần jeans Levis',
    slug: slugify('Quần jeans Levis'),
    price: 850000,
    compareAt: 950000,
    brandName: 'Levis',
    categoryName: 'Quần jeans',
    colors: ['DarkBlue', 'Blue', 'Black'],
    sizes: defaultSizes,
    images: [
      'https://images.unsplash.com/photo-1503341455253-b2e723bb3dbb?w=600',
      'https://underness.com/wp-content/uploads/2024/06/kiotviet_aa5ea36fbbfa9cdab876eda71167f5c6.jpg',
    ],
    stockOnHand: 120,
  },
  {
    name: 'Giày sneaker Adidas Ultraboost',
    slug: slugify('Giày sneaker Adidas Ultraboost'),
    price: 3200000,
    compareAt: 3500000,
    brandName: 'Adidas',
    categoryName: 'Giày sneaker',
    colors: ['Black', 'White', 'Grey', 'Blue'],
    sizes: defaultSizes,
    images: [
      'https://kingshoes.vn/data/upload/media/gia%CC%80y-adidas-ultraboost-1.0-limited-reflective-aq5561-king-shoes-sneaker-real-hcm-6.jpg',
      'https://images.unsplash.com/photo-1556906781-9a412961c28c?w=600',
    ],
    stockOnHand: 120,
  },
  {
    name: 'Áo khoác hoodie Nike',
    slug: slugify('Áo khoác hoodie Nike'),
    price: 990000,
    compareAt: 1150000,
    brandName: 'Nike',
    categoryName: 'Áo khoác',
    colors: ['Black', 'White', 'Red', 'Blue'],
    sizes: defaultSizes,
    images: [
      'https://product.hstatic.net/1000008082/product/1111__2__be75c08015db41d49b9345ba0b0bf3a0_master.jpeg',
      'https://images.unsplash.com/photo-1526170375885-4d8ecf77b99f?w=600',
    ],
    stockOnHand: 120,
  },
  {
    name: 'Đồng hồ Casio MTP-1302',
    slug: slugify('Đồng hồ Casio MTP-1302'),
    price: 1250000,
    compareAt: 1450000,
    brandName: 'Casio',
    categoryName: 'Đồng hồ',
    colors: ['Silver', 'Black', 'Gold'],
    sizes: ['M'], // đồng hồ one-size
    images: [
      'https://images.unsplash.com/photo-1507679799987-c73779587ccf?w=600',
      'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=600',
    ],
    stockOnHand: 80,
  },
  {
    name: 'Áo thun basic H&M',
    slug: slugify('Áo thun basic H&M'),
    price: 290000,
    compareAt: 350000,
    brandName: 'H&M',
    categoryName: 'Áo thun',
    colors: ['Black', 'White', 'Grey', 'Pink'],
    sizes: defaultSizes,
    images: [
      'https://images.unsplash.com/photo-1512436991641-6745cdb1723f?w=600',
      'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=600',
    ],
    stockOnHand: 150,
  },
  {
    name: 'Quần tây nam Owen',
    slug: slugify('Quần tây nam Owen'),
    price: 650000,
    compareAt: 750000,
    brandName: 'Owen',
    categoryName: 'Quần tây',
    colors: ['Black', 'Navy', 'Grey'],
    sizes: defaultSizes,
    images: [
      'https://images.unsplash.com/photo-1512436991641-6745cdb1723f?w=600',
      'https://images.unsplash.com/photo-1583002197821-b9e3b955cb3d?w=600',
    ],
    stockOnHand: 110,
  },
  {
    name: 'Blazer Zara Slim Fit',
    slug: slugify('Blazer Zara Slim Fit'),
    price: 1290000,
    compareAt: 1490000,
    brandName: 'Zara',
    categoryName: 'Áo khoác',
    colors: ['Black', 'Navy', 'Beige'],
    sizes: defaultSizes,
    images: [
      'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=600',
      'https://images.unsplash.com/photo-1512436991641-6745cdb1723f?w=600',
    ],
    stockOnHand: 90,
  },


  {
    name: 'Áo polo Lacoste Slim',
    slug: slugify('Áo polo Lacoste Slim'),
    price: 1200000,
    compareAt: 1400000,
    brandName: 'Lacoste',
    categoryName: 'Áo thun',
    colors: ['White', 'Green', 'Navy'],
    sizes: defaultSizes,
    images: [
      'https://images.unsplash.com/photo-1512436991641-6745cdb1723f?w=600',
      'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=600',
    ],
    stockOnHand: 90,
  },
  {
    name: 'Giày New Balance 574 Classic',
    slug: slugify('Giày New Balance 574 Classic'),
    price: 2200000,
    compareAt: 2500000,
    brandName: 'New Balance',
    categoryName: 'Giày sneaker',
    colors: ['Grey', 'Navy', 'Black'],
    sizes: defaultSizes,
    images: [
      'https://images.unsplash.com/photo-1556906781-9a412961c28c?w=600',
      'https://images.unsplash.com/photo-1503341455253-b2e723bb3dbb?w=600',
    ],
    stockOnHand: 100,
  },
  //new 

  // LOL THEME (12)
  {
    name: 'Áo thun Teemo Scout’s Code',
    slug: slugify('Áo thun Teemo Scouts Code'),
    price: 320000,
    compareAt: 380000,
    brandName: 'H&M',
    categoryName: 'Áo thun',
    colors: ['Black', 'White', 'Green', 'Brown'],
    sizes: defaultSizes,
    images: ['https://i.imgur.com/2n8E3rE.jpeg', 'https://i.imgur.com/3FzFELT.jpeg'],
    stockOnHand: 100,
  },
  {
    name: 'Áo thun Yasuo The Unforgiven',
    slug: slugify('Áo thun Yasuo The Unforgiven'),
    price: 350000,
    compareAt: 420000,
    brandName: 'H&M',
    categoryName: 'Áo thun',
    colors: ['Black', 'White', 'Blue', 'Red'],
    sizes: defaultSizes,
    images: ['https://i.imgur.com/pxGin5v.jpeg', 'https://i.imgur.com/wSZcVQz.jpeg'],
    stockOnHand: 100,
  },
  {
    name: 'Áo thun Ahri K/DA',
    slug: slugify('Áo thun Ahri KDA'),
    price: 360000,
    compareAt: 420000,
    brandName: 'Uniqlo',
    categoryName: 'Áo thun',
    colors: ['Black', 'White', 'Purple', 'Pink'],
    sizes: defaultSizes,
    images: ['https://i.imgur.com/pbmA5KG.jpeg', 'https://i.imgur.com/3FzFELT.jpeg'],
    stockOnHand: 100,
  },
  {
    name: 'Áo thun Jinx Arcane',
    slug: slugify('Áo thun Jinx Arcane'),
    price: 370000,
    compareAt: 430000,
    brandName: 'H&M',
    categoryName: 'Áo thun',
    colors: ['Black', 'White', 'Cyan', 'Pink'],
    sizes: defaultSizes,
    images: ['https://i.imgur.com/B67e7Dk.jpeg', 'https://i.imgur.com/ZhbvGu0.jpeg'],
    stockOnHand: 100,
  },
  {
    name: 'Áo thun Lee Sin Dragon Fist',
    slug: slugify('Áo thun Lee Sin Dragon Fist'),
    price: 350000,
    compareAt: 420000,
    brandName: 'Uniqlo',
    categoryName: 'Áo thun',
    colors: ['Black', 'White', 'Red', 'Yellow'],
    sizes: defaultSizes,
    images: ['https://i.imgur.com/WnPLg4M.jpeg', 'https://i.imgur.com/uVf64lZ.jpeg'],
    stockOnHand: 100,
  },
  {
    name: 'Áo sơ mi Piltover Gentlemen',
    slug: slugify('Áo sơ mi Piltover Gentlemen'),
    price: 420000,
    compareAt: 480000,
    brandName: 'Zara',
    categoryName: 'Áo sơ mi',
    colors: ['White', 'Beige', 'Blue'],
    sizes: defaultSizes,
    images: ['https://i.imgur.com/27C9uvf.jpeg', 'https://i.imgur.com/4Lkq8E8.jpeg'],
    stockOnHand: 80,
  },
  {
    name: 'Áo sơ mi Demacia Crest',
    slug: slugify('Áo sơ mi Demacia Crest'),
    price: 430000,
    compareAt: 490000,
    brandName: 'Zara',
    categoryName: 'Áo sơ mi',
    colors: ['White', 'Blue', 'Gold'],
    sizes: defaultSizes,
    images: ['https://i.imgur.com/4CPS2tD.jpeg', 'https://i.imgur.com/27C9uvf.jpeg'],
    stockOnHand: 80,
  },
  {
    name: 'Áo sơ mi Noxus Legion',
    slug: slugify('Áo sơ mi Noxus Legion'),
    price: 450000,
    compareAt: 520000,
    brandName: 'Zara',
    categoryName: 'Áo sơ mi',
    colors: ['Black', 'Red', 'Grey'],
    sizes: defaultSizes,
    images: ['https://i.imgur.com/4Lkq8E8.jpeg', 'https://i.imgur.com/27C9uvf.jpeg'],
    stockOnHand: 80,
  },
  {
    name: 'Áo sơ mi Ionia Traditional',
    slug: slugify('Áo sơ mi Ionia Traditional'),
    price: 430000,
    compareAt: 500000,
    brandName: 'Gucci',
    categoryName: 'Áo sơ mi',
    colors: ['White', 'Pink', 'Beige'],
    sizes: defaultSizes,
    images: ['https://i.imgur.com/4CPS2tD.jpeg', 'https://i.imgur.com/WnPLg4M.jpeg'],
    stockOnHand: 80,
  },
  {
    name: 'Áo sơ mi Voidborn Style',
    slug: slugify('Áo sơ mi Voidborn Style'),
    price: 440000,
    compareAt: 510000,
    brandName: 'Gucci',
    categoryName: 'Áo sơ mi',
    colors: ['Black', 'Purple', 'Blue'],
    sizes: defaultSizes,
    images: ['https://i.imgur.com/uVf64lZ.jpeg', 'https://i.imgur.com/B67e7Dk.jpeg'],
    stockOnHand: 80,
  },
  {
    name: 'Hoodie Zed Shadow Master',
    slug: slugify('Hoodie Zed Shadow Master'),
    price: 650000,
    compareAt: 750000,
    brandName: 'Nike',
    categoryName: 'Áo khoác',
    colors: ['Black', 'Grey', 'Red'],
    sizes: defaultSizes,
    images: ['https://i.imgur.com/ZhbvGu0.jpeg', 'https://i.imgur.com/B67e7Dk.jpeg'],
    stockOnHand: 90,
  },
  {
    name: 'Jacket Vi Enforcer',
    slug: slugify('Jacket Vi Enforcer'),
    price: 690000,
    compareAt: 780000,
    brandName: 'Nike',
    categoryName: 'Áo khoác',
    colors: ['Black', 'Blue', 'Pink'],
    sizes: defaultSizes,
    images: ['https://i.imgur.com/WnPLg4M.jpeg', 'https://i.imgur.com/ZhbvGu0.jpeg'],
    stockOnHand: 90,
  },
  
];

async function main() {
  console.log('🌱 Bắt đầu seeding dữ liệu cho Ái Anh Store...');

  const passwordHash = await bcrypt.hash('123456', 10);

  // 1️⃣ ADMIN & USERS
  await prisma.user.upsert({
    where: { email: 'aianh@gmail.com' },
    update: {},
    create: {
      email: 'aianh@gmail.com',
      passwordHash,
      name: 'Admin Ái Anh',
      role: 'ADMIN',
    },
  });

  await prisma.user.createMany({
    data: [
      { email: 'staff1@aianhstore.vn', passwordHash, name: 'Nhân viên 1', role: 'STAFF' },
      { email: 'staff2@aianhstore.vn', passwordHash, name: 'Nhân viên 2', role: 'STAFF' },
    ],
  });

  const customers: { id: string; name: string | null }[] = [];
  const names = [
    'Nguyễn Minh Tâm',
    'Lê Thanh Huyền',
    'Trần Quang Dũng',
    'Phạm Thị Hương',
    'Hoàng Gia Bảo',
    'Đỗ Thị Lan Anh',
    'Lý Tuấn Kiệt',
    'Võ Hoài Nam',
    'Ngô Bảo Châu',
    'Bùi Thảo Vy',
    'Huỳnh Ngọc Khánh',
    'Đinh Đức Phát',
  ];

  for (let i = 0; i < names.length; i++) {
    const user = await prisma.user.create({
      data: {
        email: `customer${i + 1}@gmail.com`,
        passwordHash,
        name: names[i],
        role: 'CUSTOMER',
      },
    });
    customers.push(user);
  }

  // 2️⃣ ADDRESSES
  for (const u of customers) {
    await prisma.address.create({
      data: {
        userId: u.id,
        recipient: u.name || 'Khách hàng',
        phone: '090' + Math.floor(1000000 + Math.random() * 8999999),
        province: 'TP. Hồ Chí Minh',
        district: 'Quận 1',
        ward: 'Phường Bến Nghé',
        street: `Số ${Math.floor(Math.random() * 100)} Lê Lợi`,
        isDefault: true,
      },
    });
  }

  // 3️⃣ BRANDS
  const brandData = [
    { name: 'Adidas', description: 'Thương hiệu thể thao toàn cầu của Đức.' },
    { name: 'Nike', description: 'Thương hiệu thể thao lớn nhất thế giới.' },
    { name: 'Puma', description: 'Thương hiệu thể thao Đức với thiết kế mạnh mẽ.' },
    { name: 'Castore', description: 'Thương hiệu Anh Quốc hiệu suất cao.' },
    { name: 'Kappa', description: 'Thương hiệu Ý với logo Omini đặc trưng.' },
    { name: 'Uniqlo', description: 'Thời trang Nhật phong cách tối giản, tinh tế.' },
    { name: 'Levis', description: 'Huyền thoại quần jeans Mỹ.' },
    { name: 'Casio', description: 'Đồng hồ Nhật bền bỉ, giá tốt.' },
    { name: 'H&M', description: 'Thời trang nhanh phổ biến toàn cầu.' },
    { name: 'Owen', description: 'Thời trang nam Việt Nam.' },
    { name: 'Zara', description: 'Thời trang nhanh Tây Ban Nha hiện đại.' },
    { name: 'Gucci', description: 'Thương hiệu cao cấp Ý, sang trọng.' },
    { name: 'Lacoste', description: 'Thời trang Pháp với áo polo nổi tiếng.' },
    { name: 'New Balance', description: 'Thương hiệu giày Mỹ được ưa chuộng.' },
  ];

  const brandRecords = await Promise.all(
    brandData.map((b) =>
      prisma.brand.create({
        data: {
          name: b.name,
          slug: slugify(b.name),
          email: `${slugify(b.name)}@aianhstore.vn`,
          phone: '090' + Math.floor(1000000 + Math.random() * 8999999),
          description: b.description,
        },
      }),
    ),
  );
  const brandByName = new Map(brandRecords.map((b) => [b.name, b]));

  // 4️⃣ CATEGORIES
  const catNames = [
    'Áo sơ mi',
    'Áo thun',
    'Áo khoác',
    'Quần jeans',
    'Quần tây',
    'Giày sneaker',
    'Giày thể thao',
    'Bộ quần áo thể thao',
    'Đồng hồ',
  ];

  const categoryRecords = await Promise.all(
    catNames.map((name) =>
      prisma.category.create({
        data: {
          name,
          slug: slugify(name),
        },
      }),
    ),
  );
  const categoryByName = new Map(categoryRecords.map((c) => [c.name, c]));

  // 5️⃣ PRODUCTS (72)
  const footballProducts = createFootballProducts();
  const productConfigs: SimpleProductConfig[] = [...footballProducts, ...fashionAndLolProducts];

  console.log(`🧾 Tổng số sản phẩm cấu hình: ${productConfigs.length}`);


  const products: any[] = [];

  for (const cfg of productConfigs) {
    const brand = brandByName.get(cfg.brandName);
    const category = categoryByName.get(cfg.categoryName);
    if (!brand) {
      throw new Error(`Không tìm thấy brand "${cfg.brandName}" cho sản phẩm "${cfg.name}"`);
    }
    if (!category) {
      throw new Error(`Không tìm thấy category "${cfg.categoryName}" cho sản phẩm "${cfg.name}"`);
    }

    const shortDesc =
      cfg.shortDesc || `Sản phẩm ${cfg.name} chính hãng ${cfg.brandName} tại Ái Anh Store.`;
    const longDesc =
      cfg.longDesc ||
      `Thiết kế hiện đại, chất liệu cao cấp, phù hợp nhiều phong cách. Sản phẩm ${cfg.name} từ thương hiệu ${cfg.brandName}, được phân phối bởi Ái Anh Store.`;

    const variantsData = [];
    for (const color of cfg.colors) {
      for (const size of cfg.sizes) {
        variantsData.push({
          sku: buildSku(cfg.slug.toUpperCase(), color, size),
          optionJson: { color, size },
        });
      }
    }

    const product = await prisma.product.create({
      data: {
        name: cfg.name,
        slug: cfg.slug,
        price: cfg.price,
        compareAt: cfg.compareAt,
        brandId: brand.id,
        categoryId: category.id,
        shortDesc,
        longDesc,
        status: 'PUBLISHED',
        images: {
          create: cfg.images.map((url, index) => ({
            url,
            isPrimary: index === 0,
          })),
        },
        variants: {
          create: variantsData,
        },
      },
      include: { variants: true },
    });

    await prisma.inventory.createMany({
      data: product.variants.map((v: any) => ({
        variantId: v.id,
        stockOnHand: cfg.stockOnHand ?? 150,
        stockReserved: 0,
      })),
    });

    products.push(product);
  }

  // 6️⃣ PROMOTIONS
  for (let i = 1; i <= 10; i++) {
    await prisma.promotion.create({
      data: {
        name: `Khuyến mãi ${i}`,
        type: i % 2 === 0 ? 'percentage' : 'fixed',
        value: i % 2 === 0 ? 10 : 50000,
        minOrderTotal: 100000,
        startAt: new Date(),
        endAt: new Date(Date.now() + 1000 * 60 * 60 * 24 * 30),
        usageLimit: 100,
        status: 'ACTIVE',
      },
    });
  }

  // 7️⃣ COUPONS
  for (let i = 1; i <= 10; i++) {
    await prisma.coupon.create({
      data: {
        code: `AIAH${i}OFF`,
        type: 'fixed',
        value: 10000 * i,
        minOrderTotal: 50000,
        startAt: new Date(),
        endAt: new Date(Date.now() + 1000 * 60 * 60 * 24 * 60),
        maxUses: 100,
        used: 0,
        status: 'ACTIVE',
      },
    });
  }

  // 8️⃣ ORDERS + PAYMENTS + SHIPMENTS
  for (let i = 0; i < 10; i++) {
    const c = customers[i % customers.length];
    const prod = products[i % products.length];
    const address = await prisma.address.findFirst({ where: { userId: c.id } });

    if (!address) continue;

    const order = await prisma.order.create({
      data: {
        code: `ORD-${Date.now()}-${i}`,
        userId: c.id,
        addressId: address.id,
        subtotal: prod.price,
        discountTotal: 0,
        shippingFee: 30000,
        taxTotal: 0,
        grandTotal: prod.price + 30000,
        paymentStatus: 'PAID',
        fulfillmentStatus: 'DELIVERED',
        items: {
          create: [
            {
              productId: prod.id,
              variantId: prod.variants[0].id,
              name: prod.name,
              sku: prod.variants[0].sku,
              price: prod.price,
              qty: 1,
              discount: 0,
              total: prod.price,
            },
          ],
        },
      },
    });

    await prisma.payment.create({
      data: {
        orderId: order.id,
        method: 'VNPAY',
        provider: 'VNPAY',
        amount: order.grandTotal,
        currency: 'VND',
        status: 'PAID',
      },
    });

    await prisma.shipment.create({
      data: {
        orderId: order.id,
        provider: 'GHN',
        fee: 30000,
        tracking: `GHN-${order.code}`,
        status: 'DELIVERED',
      },
    });
  }

  // 9️⃣ REVIEWS
  const sampleReviews = [
    'Sản phẩm rất đẹp, chất liệu mềm mại.',
    'Đóng gói cẩn thận, giao hàng nhanh.',
    'Màu sắc giống hình, mặc rất thoải mái.',
    'Giày đi êm chân, rất hài lòng.',
    'Sẽ ủng hộ shop lần sau!',
  ];

  for (const prod of products) {
    for (let i = 0; i < 2; i++) {
      const user = customers[(i + 2) % customers.length];
      await prisma.review.create({
        data: {
          productId: prod.id,
          userId: user.id,
          rating: 4 + (i % 2),
          title: 'Đánh giá sản phẩm',
          content: sampleReviews[Math.floor(Math.random() * sampleReviews.length)],
          status: 'APPROVED',
        },
      });
    }
  }

  
console.log("📸 Đang gán ảnh cho toàn bộ sản phẩm...");

for (const p of products) {
  const name = p.name;
  const images = await resolveProductImages(name);

  if (images.length === 0) {
    console.log(`⚠️ Product '${name}' không tìm thấy ảnh MinIO → bỏ qua`);
    continue;
  }

  // Xóa ảnh cũ (nếu có) để đảm bảo mỗi SP dùng ảnh MinIO
  await prisma.productImage.deleteMany({
    where: { productId: p.id },
  });

  // Tạo ảnh mới
  for (let i = 0; i < images.length; i++) {
    await prisma.productImage.create({
      data: {
        productId: p.id,
        url: images[i],
        isPrimary: i === 0,
      },
    });
  }

  console.log(`✔️ Gán ${images.length} ảnh cho: ${name}`);
}

console.log("🎉 Hoàn tất gán ảnh cho 72 sản phẩm!");

  console.log('✅ Seeding hoàn tất cho Ái Anh Store (72 sản phẩm)!');
  // 🔟 BANNERS — chọn ngẫu nhiên 10 sản phẩm
console.log("🎨 Đang tạo banner ngẫu nhiên từ sản phẩm...");

const shuffled = [...products].sort(() => Math.random() - 0.5);
const random10 = shuffled.slice(0, 10);

for (const p of random10) {
  const primaryImage = await prisma.productImage.findFirst({
    where: { productId: p.id, isPrimary: true },
  });

  await prisma.banner.create({
    data: {
      id: `${p.id}-a`,
      title: p.name,
      imageUrl: primaryImage?.url ?? "",
      linkUrl: `/product/${p.id}`,
      position: `home-${p.id}`,
      isActive: true,
    },
  });

  console.log(`✔️ Banner tạo từ: ${p.name} → ${primaryImage?.url}`);
}
}

main()
  .catch((e) => {
    console.error('❌ Seed error:', e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
