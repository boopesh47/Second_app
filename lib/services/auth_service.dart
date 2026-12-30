import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/user_model.dart';
import '../utilities/constants.dart';

class AuthService {
  FirebaseAuth get _auth => FirebaseAuth.instance;
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<AppUser?> getUserProfile(String uid) async {
    final doc = await _db.collection(AppConstants.usersCollection).doc(uid).get();
    if (!doc.exists || doc.data() == null) return null;
    return AppUser.fromMap(doc.data()!, doc.id);
  }

  Stream<AppUser?> watchUserProfile(String uid) {
    return _db.collection(AppConstants.usersCollection).doc(uid).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return AppUser.fromMap(doc.data()!, doc.id);
    });
  }

  Future<AppUser> registerCitizen({
    required String name,
    required String email,
    required String password,
    String? phone,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final uid = credential.user!.uid;
    final user = AppUser(
      uid: uid,
      name: name.trim(),
      email: email.trim(),
      phone: (phone != null && phone.trim().isEmpty) ? null : phone?.trim(),
      role: AppConstants.roleCitizen, // ALWAYS citizen for public registration
      isActive: true,
      createdAt: DateTime.now(),
    );

    await _db.collection(AppConstants.usersCollection).doc(uid).set({
      'name': user.name,
      'email': user.email,
      'phone': user.phone,
      'role': AppConstants.roleCitizen,
      'isActive': true,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await credential.user!.updateDisplayName(name.trim());
    return user;
  }

  Future<AppUser> login({required String email, required String password}) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final profile = await getUserProfile(credential.user!.uid);
    if (profile == null) {
      // Fallback: create a minimal citizen profile if missing (should not happen normally)
      final fallback = AppUser(
        uid: credential.user!.uid,
        name: credential.user!.displayName ?? 'User',
        email: credential.user!.email ?? email.trim(),
        role: AppConstants.roleCitizen,
        isActive: true,
        createdAt: DateTime.now(),
      );
      await _db.collection(AppConstants.usersCollection).doc(fallback.uid).set({
        'name': fallback.name,
        'email': fallback.email,
        'phone': null,
        'role': AppConstants.roleCitizen,
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
      });
      return fallback;
    }
    if (!profile.isActive) {
      await _auth.signOut();
      throw Exception('This account has been deactivated. Please contact the administrator.');
    }
    return profile;
  }

  Future<void> sendPasswordReset(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// Creates an authority account without signing out the current admin.
  /// Uses a secondary Firebase app instance.
  Future<AppUser> createAuthorityAccount({
    required String name,
    required String email,
    required String password,
    String? phone,
    String? departmentId,
    String? departmentName,
  }) async {
    FirebaseApp secondaryApp = await Firebase.initializeApp(
      name: 'SecondaryAuth',
      options: Firebase.app().options,
    );
    try {
      final secondaryAuth = FirebaseAuth.instanceFor(app: secondaryApp);
      final credential = await secondaryAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final uid = credential.user!.uid;
      await _db.collection(AppConstants.usersCollection).doc(uid).set({
        'name': name.trim(),
        'email': email.trim(),
        'phone': (phone != null && phone.trim().isEmpty) ? null : phone?.trim(),
        'role': AppConstants.roleAuthority,
        'isActive': true,
        'departmentId': departmentId,
        'departmentName': departmentName,
        'createdAt': FieldValue.serverTimestamp(),
      });
      await secondaryAuth.signOut();
      return AppUser(
        uid: uid,
        name: name.trim(),
        email: email.trim(),
        phone: phone?.trim(),
        role: AppConstants.roleAuthority,
        isActive: true,
        createdAt: DateTime.now(),
      );
    } finally {
      await secondaryApp.delete();
    }
  }
}

