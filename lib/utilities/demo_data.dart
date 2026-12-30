import '../models/report_model.dart';
import '../models/user_model.dart';
import '../models/department_model.dart';
import '../models/notification_model.dart';
import 'constants.dart';

class DemoData {
  static final AppUser citizen = AppUser(
    uid: 'demo-citizen',
    name: 'Asha Sharma',
    email: 'asha@example.com',
    phone: '9876543210',
    role: AppConstants.roleCitizen,
    createdAt: DateTime.now().subtract(const Duration(days: 10)),
  );

  static final AppUser authority = AppUser(
    uid: 'demo-authority',
    name: 'Ravi Kumar',
    email: 'ravi.authority@example.com',
    phone: '9123456780',
    role: AppConstants.roleAuthority,
    departmentId: 'dept-1',
    departmentName: 'Roads and Footpaths',
    createdAt: DateTime.now().subtract(const Duration(days: 20)),
  );

  static final AppUser admin = AppUser(
    uid: 'demo-admin',
    name: 'Admin User',
    email: 'admin@example.com',
    role: AppConstants.roleAdmin,
    createdAt: DateTime.now().subtract(const Duration(days: 30)),
  );

  static final List<AppUser> users = [citizen, authority, admin];

  static final List<DepartmentModel> departments = const [
    DepartmentModel(id: 'dept-1', name: 'Roads and Footpaths', description: 'Handles footpaths, ramps, and road accessibility.'),
    DepartmentModel(id: 'dept-2', name: 'Public Infrastructure', description: 'Public buildings and facilities.'),
    DepartmentModel(id: 'dept-3', name: 'Accessibility Services', description: 'Accessibility audits and services.'),
  ];

  static final List<ReportModel> reports = [
    ReportModel(
      id: 'r1',
      citizenId: 'demo-citizen',
      citizenName: 'Asha Sharma',
      title: 'Broken ramp near bus stop',
      description: 'The ramp at the main bus stop is cracked and unsafe for wheelchair users.',
      category: 'Broken ramps',
      imageUrl: '',
      latitude: 17.3850,
      longitude: 78.4867,
      addressNote: 'Main Bus Stop, Central Road',
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      status: AppConstants.statusPending,
      assignedDepartmentName: 'Roads and Footpaths',
      assignedDepartmentId: 'dept-1',
    ),
    ReportModel(
      id: 'r2',
      citizenId: 'demo-citizen',
      citizenName: 'Asha Sharma',
      title: 'Blocked footpath by construction',
      description: 'Construction material blocks the footpath, forcing pedestrians onto the road.',
      category: 'Blocked footpaths',
      imageUrl: '',
      latitude: 17.3870,
      longitude: 78.4880,
      addressNote: 'Market Street',
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
      status: AppConstants.statusInProgress,
      assignedDepartmentId: 'dept-1',
      assignedDepartmentName: 'Roads and Footpaths',
      assignedAuthorityId: 'demo-authority',
      assignedAuthorityName: 'Ravi Kumar',
    ),
    ReportModel(
      id: 'r3',
      citizenId: 'demo-citizen',
      citizenName: 'Asha Sharma',
      title: 'Lift not working at station',
      description: 'The accessible lift at the metro station has been out of order for a week.',
      category: 'Out-of-order lifts',
      imageUrl: '',
      latitude: 17.3910,
      longitude: 78.4920,
      addressNote: 'Metro Station Gate 2',
      createdAt: DateTime.now().subtract(const Duration(days: 9)),
      status: AppConstants.statusFixed,
      assignedDepartmentId: 'dept-2',
      assignedDepartmentName: 'Public Infrastructure',
      resolutionComments: 'Lift repaired and tested.',
    ),
  ];

  static final List<AppNotification> notifications = [
    AppNotification(id: 'n1', userId: 'demo-citizen', title: 'Report submitted', message: 'Your report "Broken ramp near bus stop" was submitted.', type: 'submitted', reportId: 'r1', createdAt: DateTime.now().subtract(const Duration(days: 2))),
    AppNotification(id: 'n2', userId: 'demo-citizen', title: 'Report in progress', message: 'Your report "Blocked footpath by construction" is now In Progress.', type: 'status', reportId: 'r2', createdAt: DateTime.now().subtract(const Duration(days: 1))),
  ];
}
