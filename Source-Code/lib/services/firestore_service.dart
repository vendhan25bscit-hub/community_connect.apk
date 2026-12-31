import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import '../models/admin_records.dart';
import '../models/chat_message.dart';
import '../models/community_member.dart';
import '../models/community_notification.dart';
import '../models/opportunity.dart';
import '../models/user_role.dart';
import '../models/volunteer_application.dart';

/// Cloud Firestore persistence service managing collections for users, NGOs,
/// opportunities, applications, notifications, and messages.
class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore}) : _firestore = firestore;

  final FirebaseFirestore? _firestore;

  static const String usersCollection = 'users';
  static const String ngosCollection = 'ngos';
  static const String opportunitiesCollection = 'opportunities';
  static const String applicationsCollection = 'applications';
  static const String notificationsCollection = 'notifications';
  static const String messagesCollection = 'messages';

  FirebaseFirestore? get _db {
    if (_firestore != null) return _firestore;
    if (Firebase.apps.isEmpty) return null;
    return FirebaseFirestore.instance;
  }

  Future<void> _runWrite(Future<void> Function(FirebaseFirestore db) action) async {
    final db = _db;
    if (db == null) return;
    try {
      await action(db);
    } catch (_) {
      // Prevent unhandled async exceptions when offline or before rules are configured.
    }
  }

  // --- Users CRUD ---

  Future<void> upsertUserProfile(String userId, CommunityMember member) async {
    await _runWrite(
      (db) => db.collection(usersCollection).doc(userId).set(
            member.toJson(),
            SetOptions(merge: true),
          ),
    );
  }

  Future<List<ManagedUser>> fetchUsers() async {
    final db = _db;
    if (db == null) return const <ManagedUser>[];
    final snap = await db.collection(usersCollection).get();
    return snap.docs.map((doc) {
      final data = doc.data();
      final roleName = data['role'] as String? ?? 'volunteer';
      final role = UserRole.values.firstWhere(
        (r) => r.name == roleName || r.label == roleName,
        orElse: () => UserRole.volunteer,
      );
      return ManagedUser(
        id: doc.id,
        name: data['name'] as String? ?? 'Member',
        email: data['email'] as String? ?? '',
        role: role,
        isActive: data['isActive'] as bool? ?? true,
      );
    }).toList();
  }

  Future<void> updateUserStatus(String userId, bool isActive) async {
    await _runWrite(
      (db) => db.collection(usersCollection).doc(userId).set(
            <String, dynamic>{'isActive': isActive},
            SetOptions(merge: true),
          ),
    );
  }

  Future<void> deleteUser(String userId) async {
    await _runWrite((db) => db.collection(usersCollection).doc(userId).delete());
  }

  // --- NGOs CRUD ---

  Future<void> upsertNgo(ManagedNgo ngo) async {
    await _runWrite(
      (db) => db.collection(ngosCollection).doc(ngo.id).set(<String, dynamic>{
            'name': ngo.name,
            'district': ngo.district,
            'isVerified': ngo.isVerified,
          }),
    );
  }

  Future<List<ManagedNgo>> fetchNgos() async {
    final db = _db;
    if (db == null) return const <ManagedNgo>[];
    final snap = await db.collection(ngosCollection).get();
    return snap.docs.map((doc) {
      final data = doc.data();
      return ManagedNgo(
        id: doc.id,
        name: data['name'] as String? ?? '',
        district: data['district'] as String? ?? '',
        isVerified: data['isVerified'] as bool? ?? false,
      );
    }).toList();
  }

  Future<void> updateNgoVerification(String ngoId, bool isVerified) async {
    await _runWrite(
      (db) => db.collection(ngosCollection).doc(ngoId).set(
            <String, dynamic>{'isVerified': isVerified},
            SetOptions(merge: true),
          ),
    );
  }

  Future<void> deleteNgo(String ngoId) async {
    await _runWrite((db) => db.collection(ngosCollection).doc(ngoId).delete());
  }

  // --- Opportunities CRUD ---

  Future<void> createOpportunity(Opportunity opportunity) async {
    await _runWrite(
      (db) => db
          .collection(opportunitiesCollection)
          .doc(opportunity.id)
          .set(_opportunityToMap(opportunity)),
    );
  }

  Future<List<Opportunity>> fetchOpportunities() async {
    final db = _db;
    if (db == null) return const <Opportunity>[];
    final snap = await db.collection(opportunitiesCollection).get();
    return snap.docs.map((doc) {
      final data = doc.data();
      return Opportunity(
        id: doc.id,
        title: data['title'] as String? ?? '',
        imageLabel: data['imageLabel'] as String? ?? '',
        location: data['location'] as String? ?? '',
        date: data['date'] as String? ?? '',
        dateBucket: data['dateBucket'] as String? ?? 'This Weekend',
        description: data['description'] as String? ?? '',
        category: data['category'] as String? ?? 'Cleanups',
        organization: data['organization'] as String? ?? '',
        organizationAbout: data['organizationAbout'] as String? ?? '',
        organizationContact: data['organizationContact'] as String? ?? '',
        requiredSkills:
            (data['requiredSkills'] as List<dynamic>?)?.cast<String>() ??
                const <String>[],
      );
    }).toList();
  }

  Future<void> updateOpportunity(Opportunity opportunity) async {
    await _runWrite(
      (db) => db
          .collection(opportunitiesCollection)
          .doc(opportunity.id)
          .set(_opportunityToMap(opportunity), SetOptions(merge: true)),
    );
  }

  Future<void> deleteOpportunity(String opportunityId) async {
    await _runWrite(
      (db) => db.collection(opportunitiesCollection).doc(opportunityId).delete(),
    );
  }

  Map<String, dynamic> _opportunityToMap(Opportunity opportunity) =>
      <String, dynamic>{
        'title': opportunity.title,
        'imageLabel': opportunity.imageLabel,
        'location': opportunity.location,
        'date': opportunity.date,
        'dateBucket': opportunity.dateBucket,
        'description': opportunity.description,
        'category': opportunity.category,
        'organization': opportunity.organization,
        'organizationAbout': opportunity.organizationAbout,
        'organizationContact': opportunity.organizationContact,
        'requiredSkills': opportunity.requiredSkills,
      };

  // --- Applications CRUD ---

  Future<void> createApplication(VolunteerApplication application) async {
    await _runWrite(
      (db) => db.collection(applicationsCollection).doc(application.id).set(
        <String, dynamic>{
          'opportunityId': application.opportunityId,
          'opportunityTitle': application.opportunityTitle,
          'organization': application.organization,
          'date': application.date,
          'location': application.location,
          'status': application.status.name,
          'appliedAtLabel': application.appliedAtLabel,
          'applicantName': application.applicantName,
          'applicantEmail': application.applicantEmail,
        },
      ),
    );
  }

  Future<List<VolunteerApplication>> fetchApplications() async {
    final db = _db;
    if (db == null) return const <VolunteerApplication>[];
    final snap = await db.collection(applicationsCollection).get();
    return snap.docs.map((doc) {
      final data = doc.data();
      final statusName = data['status'] as String? ?? 'pending';
      final status = ApplicationStatus.values.firstWhere(
        (s) => s.name == statusName,
        orElse: () => ApplicationStatus.pending,
      );
      return VolunteerApplication(
        id: doc.id,
        opportunityId: data['opportunityId'] as String? ?? '',
        opportunityTitle: data['opportunityTitle'] as String? ?? '',
        organization: data['organization'] as String? ?? '',
        date: data['date'] as String? ?? '',
        location: data['location'] as String? ?? '',
        status: status,
        appliedAtLabel: data['appliedAtLabel'] as String? ?? '',
        applicantName: data['applicantName'] as String? ?? 'Volunteer',
        applicantEmail: data['applicantEmail'] as String? ?? '',
      );
    }).toList();
  }

  Future<void> updateApplicationStatus(
    String applicationId,
    ApplicationStatus status,
  ) async {
    await _runWrite(
      (db) => db.collection(applicationsCollection).doc(applicationId).set(
            <String, dynamic>{'status': status.name},
            SetOptions(merge: true),
          ),
    );
  }

  Future<void> deleteApplication(String applicationId) async {
    await _runWrite(
      (db) => db.collection(applicationsCollection).doc(applicationId).delete(),
    );
  }

  // --- Notifications CRUD ---

  Future<void> createNotification(CommunityNotification notification) async {
    await _runWrite(
      (db) => db.collection(notificationsCollection).doc(notification.id).set(
        <String, dynamic>{
          'title': notification.title,
          'body': notification.body,
          'timeAgo': notification.timeAgo,
          'type': notification.type.name,
          'opportunityId': notification.opportunityId,
          'isRead': notification.isRead,
        },
      ),
    );
  }

  Future<List<CommunityNotification>> fetchNotifications() async {
    final db = _db;
    if (db == null) return const <CommunityNotification>[];
    final snap = await db.collection(notificationsCollection).get();
    return snap.docs.map((doc) {
      final data = doc.data();
      final typeName = data['type'] as String? ?? 'update';
      final type = NotificationType.values.firstWhere(
        (t) => t.name == typeName,
        orElse: () => NotificationType.update,
      );
      return CommunityNotification(
        id: doc.id,
        title: data['title'] as String? ?? '',
        body: data['body'] as String? ?? '',
        timeAgo: data['timeAgo'] as String? ?? '',
        type: type,
        opportunityId: data['opportunityId'] as String?,
        isRead: data['isRead'] as bool? ?? false,
      );
    }).toList();
  }

  Future<void> markNotificationRead(String notificationId) async {
    await _runWrite(
      (db) => db.collection(notificationsCollection).doc(notificationId).set(
            <String, dynamic>{'isRead': true},
            SetOptions(merge: true),
          ),
    );
  }

  Future<void> deleteNotification(String notificationId) async {
    await _runWrite(
      (db) => db.collection(notificationsCollection).doc(notificationId).delete(),
    );
  }

  // --- Messages CRUD ---

  Future<void> sendMessage({
    required String threadId,
    required ChatMessage message,
  }) async {
    await _runWrite(
      (db) => db.collection(messagesCollection).doc(message.id).set(
        <String, dynamic>{
          'threadId': threadId,
          'senderName': message.senderName,
          'senderRole': message.senderRole.name,
          'text': message.text,
          'timestampLabel': message.timestampLabel,
          'isFromCurrentUser': message.isFromCurrentUser,
        },
      ),
    );
  }

  Future<List<ChatMessage>> fetchMessages(String threadId) async {
    final db = _db;
    if (db == null) return const <ChatMessage>[];
    final snap = await db
        .collection(messagesCollection)
        .where('threadId', isEqualTo: threadId)
        .get();
    return snap.docs.map((doc) {
      final data = doc.data();
      final roleName = data['senderRole'] as String? ?? 'volunteer';
      final role = UserRole.values.firstWhere(
        (r) => r.name == roleName,
        orElse: () => UserRole.volunteer,
      );
      return ChatMessage(
        id: doc.id,
        senderName: data['senderName'] as String? ?? '',
        senderRole: role,
        text: data['text'] as String? ?? '',
        timestampLabel: data['timestampLabel'] as String? ?? '',
        isFromCurrentUser: data['isFromCurrentUser'] as bool? ?? false,
      );
    }).toList();
  }

  Future<void> deleteMessage(String messageId) async {
    await _runWrite(
      (db) => db.collection(messagesCollection).doc(messageId).delete(),
    );
  }
}
