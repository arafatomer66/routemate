import { PrismaClient, Recurrence, VehicleType } from '@prisma/client';

const prisma = new PrismaClient();

const drivers = [
  {
    phone: '+8801711000001',
    name: 'Rakib Hasan',
    gender: 'male' as const,
    photoUrl: 'https://i.pravatar.cc/200?img=12',
    ratingAvg: 4.9,
    ratingCount: 23,
    vehicle: {
      type: VehicleType.car,
      makeModel: 'Toyota Aqua',
      plateNumber: 'DHA 12-3456',
      color: 'White',
    },
  },
  {
    phone: '+8801712000002',
    name: 'Sadia Rahman',
    gender: 'female' as const,
    photoUrl: 'https://i.pravatar.cc/200?img=47',
    ratingAvg: 4.8,
    ratingCount: 41,
    vehicle: {
      type: VehicleType.car,
      makeModel: 'Honda Vezel',
      plateNumber: 'DHA 14-7788',
      color: 'Pearl',
    },
  },
  {
    phone: '+8801713000003',
    name: 'Imran Chowdhury',
    gender: 'male' as const,
    photoUrl: 'https://i.pravatar.cc/200?img=33',
    ratingAvg: 4.7,
    ratingCount: 12,
    vehicle: {
      type: VehicleType.car,
      makeModel: 'Toyota Allion',
      plateNumber: 'DHA 11-2233',
      color: 'Silver',
    },
  },
  {
    phone: '+8801714000004',
    name: 'Tanvir Ahmed',
    gender: 'male' as const,
    photoUrl: 'https://i.pravatar.cc/200?img=68',
    ratingAvg: 5.0,
    ratingCount: 7,
    vehicle: {
      type: VehicleType.car,
      makeModel: 'Toyota Premio',
      plateNumber: 'DHA 18-4455',
      color: 'Black',
    },
  },
  {
    phone: '+8801715000005',
    name: 'Nusrat Jahan',
    gender: 'female' as const,
    photoUrl: 'https://i.pravatar.cc/200?img=49',
    ratingAvg: 4.6,
    ratingCount: 18,
    vehicle: {
      type: VehicleType.car,
      makeModel: 'Suzuki Swift',
      plateNumber: 'DHA 19-9911',
      color: 'Blue',
    },
  },
];

// All inside the pilot bbox (23.73–23.80 lat, 90.37–90.43 lng)
const routeTemplates = [
  {
    originLat: 23.7461, originLng: 90.3742, originLabel: 'Dhanmondi 27',
    destLat: 23.7806, destLng: 90.4193, destLabel: 'Gulshan 1',
    seatsAvailable: 3,
    notes: 'Daily morning commute. AC car, no smoking please.',
    recurrence: Recurrence.weekdays,
    departHourLocal: 9,
  },
  {
    originLat: 23.7387, originLng: 90.3766, originLabel: 'Dhanmondi 32',
    destLat: 23.7925, destLng: 90.4078, destLabel: 'Banani 11',
    seatsAvailable: 2,
    notes: 'Office route. Leaves on time.',
    recurrence: Recurrence.weekdays,
    departHourLocal: 8,
  },
  {
    originLat: 23.7515, originLng: 90.3823, originLabel: 'Dhanmondi 15',
    destLat: 23.7958, destLng: 90.4125, destLabel: 'Banani DOHS',
    seatsAvailable: 1,
    notes: 'Quiet ride. Like to listen to podcasts.',
    recurrence: Recurrence.one_time,
    departHourLocal: 10,
  },
  {
    originLat: 23.7421, originLng: 90.3712, originLabel: 'Dhanmondi Lake',
    destLat: 23.7858, destLng: 90.4218, destLabel: 'Gulshan 2',
    seatsAvailable: 2,
    notes: 'Evening pickup near Rapa Plaza.',
    recurrence: Recurrence.weekly,
    departHourLocal: 18,
  },
  {
    originLat: 23.7472, originLng: 90.3789, originLabel: 'Dhanmondi 8/A',
    destLat: 23.7888, destLng: 90.4156, destLabel: 'Gulshan Circle 2',
    seatsAvailable: 3,
    notes: 'Flexible on pickup time +/- 10 min.',
    recurrence: Recurrence.weekdays,
    departHourLocal: 9,
  },
];

function nextDeparture(hourLocal: number, daysAhead = 0): Date {
  const d = new Date();
  d.setDate(d.getDate() + daysAhead);
  // Bangladesh is UTC+6, so a "9am Dhaka" is 3am UTC
  d.setUTCHours(hourLocal - 6, 0, 0, 0);
  if (d < new Date()) d.setUTCDate(d.getUTCDate() + 1);
  return d;
}

async function main() {
  console.log('Seeding RouteMate demo data...');

  for (let i = 0; i < drivers.length; i++) {
    const d = drivers[i];
    const user = await prisma.user.upsert({
      where: { phone: d.phone },
      update: {
        name: d.name,
        gender: d.gender,
        photoUrl: d.photoUrl,
        ratingAvg: d.ratingAvg,
        ratingCount: d.ratingCount,
        verificationStatus: 'approved',
        phoneVerified: true,
      },
      create: {
        phone: d.phone,
        name: d.name,
        gender: d.gender,
        photoUrl: d.photoUrl,
        ratingAvg: d.ratingAvg,
        ratingCount: d.ratingCount,
        verificationStatus: 'approved',
        phoneVerified: true,
      },
    });

    // Vehicle
    const existingVehicle = await prisma.vehicle.findFirst({
      where: { userId: user.id },
    });
    const vehicle = existingVehicle ?? await prisma.vehicle.create({
      data: {
        userId: user.id,
        type: d.vehicle.type,
        makeModel: d.vehicle.makeModel,
        plateNumber: d.vehicle.plateNumber,
        color: d.vehicle.color,
        registrationDocUrl: 'https://placehold.co/600x400?text=Reg+Doc',
        approved: true,
      },
    });

    // Route — pick the i-th template (each driver gets one route)
    const tpl = routeTemplates[i % routeTemplates.length];
    await prisma.route.deleteMany({ where: { driverId: user.id } });
    await prisma.route.create({
      data: {
        driverId: user.id,
        vehicleId: vehicle.id,
        originLat: tpl.originLat,
        originLng: tpl.originLng,
        originLabel: tpl.originLabel,
        destLat: tpl.destLat,
        destLng: tpl.destLng,
        destLabel: tpl.destLabel,
        departAt: nextDeparture(tpl.departHourLocal),
        recurrence: tpl.recurrence,
        seatsAvailable: tpl.seatsAvailable,
        vehicleType: d.vehicle.type,
        notes: tpl.notes,
      },
    });
  }

  const userCount = await prisma.user.count();
  const routeCount = await prisma.route.count({ where: { status: 'active' } });
  console.log(`Done. Users: ${userCount}, active routes: ${routeCount}`);
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
