import '../models/models.dart';

/// The practice's clinic (single-doctor app).
const mockClinics = <Clinic>[
  Clinic(
    id: 'c1',
    name: 'CityCare Heart Clinic',
    address: '4th Floor, Shivalik Plaza, Ambawadi, Ahmedabad 380015',
    city: 'Ahmedabad',
    phone: '+91 98250 11234',
    image: 'assets/images/clinics/c1.jpg',
    distanceKm: 2.4,
    rating: 4.8,
    openHours: 'Mon–Sat · 10:00 AM – 8:00 PM',
  ),
];

Clinic clinicById(String id) => mockClinics.first;
Clinic get practiceClinic => mockClinics.first;
