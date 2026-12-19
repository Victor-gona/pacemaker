import 'announcement_repository.dart';
import 'assistant_repository.dart';
import 'attendance_repository.dart';
import 'auth_repository.dart';
import 'learner_repository.dart';
import 'profile_repository.dart';
import 'school_repository.dart';
import 'session_repository.dart';
import 'tarl_progress_repository.dart';
import 'tarl_repository.dart';
import 'volunteer_repository.dart';

import 'firebase_auth_repository.dart';
import 'firebase_school_repository.dart';
import 'firebase_attendance_repository.dart';
import 'firebase_volunteer_repository.dart';
import 'firebase_announcement_repository.dart';
import 'firebase_learner_repository.dart';
import 'firebase_session_repository.dart';
import 'firebase_tarl_progress_repository.dart';
import 'firebase_profile_repository.dart';
import 'firebase_tarl_repository.dart';
import 'backend_assistant_repository.dart';
import 'reminding_auth_repository.dart';

// Firebase repositories
final AuthRepository authRepository =
RemindingAuthRepository(FirebaseAuthRepository());

final AttendanceRepository attendanceRepository =
FirebaseAttendanceRepository();

final SchoolRepository schoolRepository = FirebaseSchoolRepository();

final VolunteerRepository volunteerRepository =
FirebaseVolunteerRepository(
  attendance: attendanceRepository,
);

final LearnerRepository learnerRepository = FirebaseLearnerRepository();

final SessionRepository sessionRepository = FirebaseSessionRepository();

final TarlProgressRepository tarlProgressRepository =
FirebaseTarlProgressRepository();

final AnnouncementRepository announcementRepository =
FirebaseAnnouncementRepository();

final ProfileRepository profileRepository = FirebaseProfileRepository();

final TarlRepository tarlRepository = FirebaseTarlRepository();

final AssistantRepository assistantRepository =
BackendAssistantRepository();