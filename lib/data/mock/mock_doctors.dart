import '../models/models.dart';

/// This app belongs to ONE doctor. To re-brand it for another doctor change
/// the entry below (and the portrait in assets/images/doctors/).
const kPracticeDoctorId = 'd2';

/// The doctor whose "Doctor view" is shown (same person as the practice doctor).
const kDoctorModeDoctorId = kPracticeDoctorId;

const _reviews = [
  Review(author: 'Hetal Patel', rating: 5, text: 'Dr. Patel explained my angiography results so clearly that my whole family finally understood. Calm, kind and never rushed.', daysAgo: 3),
  Review(author: 'Mitesh Desai', rating: 5, text: 'Booked through the app, token tracking told me exactly when to leave home. Zero waiting-room stress.', daysAgo: 9),
  Review(author: 'Sunita Shah', rating: 4.5, text: 'My father\'s BP and cholesterol are finally under control after three visits. Video follow-ups are a blessing.', daysAgo: 21),
  Review(author: 'Imran Sheikh', rating: 5, text: 'Detailed ECG review and a simple diet plan. Highly recommended for anyone with palpitations.', daysAgo: 34),
  Review(author: 'Kiran Solanki', rating: 4.5, text: 'Very thorough. The prescription and reports were on my phone before I even reached home.', daysAgo: 52),
  Review(author: 'Dhara Parmar', rating: 5, text: 'Best cardiologist in Ahmedabad. Honest advice, no unnecessary tests.', daysAgo: 70),
];

const mockDoctors = <Doctor>[
  Doctor(
    id: 'd2',
    name: 'Dr. Rakesh Patel',
    specialtyId: 'cardio',
    specialty: 'Cardiologist',
    gender: Gender.male,
    photo: 'assets/images/doctors/rakesh.png',
    rating: 4.8,
    reviewCount: 2150,
    experienceYears: 20,
    patients: 12400,
    fee: 1000,
    videoFee: 800,
    about:
        'Dr. Rakesh Patel is a senior interventional cardiologist with 20 years of experience in preventive cardiology, complex angioplasty and heart-failure care. He has treated over 12,000 patients and believes in clear explanations, evidence-based treatment and unhurried consultations.',
    languages: ['English', 'Hindi', 'Gujarati'],
    qualification: 'MBBS, MD (Medicine), DM (Cardiology)',
    clinicId: 'c1',
    availableToday: true,
    nextAvailable: 'Today, 11:30 AM',
    reviews: _reviews,
    isTop: true,
    expertise: ['Preventive cardiology', 'Coronary angioplasty', 'Echo & stress tests', 'Heart-failure care', 'Hypertension', 'Pacemaker follow-up'],
    awards: ['Gujarat Cardiac Society Excellence Award 2022', 'Fellow, American College of Cardiology'],
    registration: 'GMC reg. no. G-42817',
  ),
];

/// Always the practice doctor (single-doctor app) – kept as a lookup so older call sites keep working.
Doctor doctorById(String id) => mockDoctors.first;
Doctor get practiceDoctor => mockDoctors.first;
