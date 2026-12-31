import 'package:flutter/foundation.dart';

import '../models/admin_records.dart';
import '../models/chat_message.dart';
import '../models/community_event.dart';
import '../models/community_member.dart';
import '../models/community_notification.dart';
import '../models/community_post.dart';
import '../models/opportunity.dart';
import '../models/user_role.dart';
import '../models/volunteer_application.dart';
import '../services/community_service.dart';
import '../services/firestore_service.dart';
import '../services/matching_service.dart';

/// State container for Volenta community feed, events, notifications, and member actions.
class CommunityProvider extends ChangeNotifier {
  CommunityProvider({
    CommunityService? service,
    MatchingService? matchingService,
    FirestoreService? firestoreService,
  })  : _service = service ?? CommunityService(),
        _matchingService = matchingService ?? const MatchingService(),
        _firestore = firestoreService ?? FirestoreService() {
    _posts = List<CommunityPost>.from(_service.getSeedPosts());
    _events = List<CommunityEvent>.from(_service.getSeedEvents());
    _opportunities = List<Opportunity>.from(_service.getSeedOpportunities());
    _member = _service.getCurrentMember();
  }

  final CommunityService _service;
  final MatchingService _matchingService;
  final FirestoreService _firestore;

  late CommunityMember _member;
  List<CommunityPost> _posts = <CommunityPost>[];
  final List<CommunityPost> _customPosts = <CommunityPost>[];
  List<CommunityEvent> _events = <CommunityEvent>[];
  List<Opportunity> _opportunities = <Opportunity>[];
  final List<VolunteerApplication> _applications = <VolunteerApplication>[
    const VolunteerApplication(
      id: 'app-seed-2',
      opportunityId: 'opp-2',
      opportunityTitle: 'After-School STEM & Reading',
      organization: 'Cedar Youth Hub',
      date: 'Sun, Jan 4 • 4:00 PM',
      location: 'Cedar Street Library',
      status: ApplicationStatus.pending,
      appliedAtLabel: '1h ago',
      applicantName: 'Meera Nair',
      applicantEmail: 'meera.nair@volenta.org',
    ),
    const VolunteerApplication(
      id: 'app-seed-1',
      opportunityId: 'past-1',
      opportunityTitle: 'Autumn Tree Planting Drive',
      organization: 'Greenview Eco Circle',
      date: 'Sun, Dec 14 • 8:00 AM',
      location: 'North Ridge Park',
      status: ApplicationStatus.completed,
      appliedAtLabel: '2w ago',
      applicantName: 'Aarav Sharma',
      applicantEmail: 'aarav.sharma@volenta.org',
    ),
  ];
  final List<CommunityNotification> _notifications = <CommunityNotification>[
    const CommunityNotification(
      id: 'notif-1',
      title: 'Lakefront Cleanup Reminder',
      body: 'East Lakefront Park cleanup starts Saturday at 7:30 AM. Bring a water bottle!',
      timeAgo: '15m ago',
      type: NotificationType.reminder,
      opportunityId: 'opp-1',
    ),
    const CommunityNotification(
      id: 'notif-2',
      title: 'New Opportunity: Senior Wellness Camp',
      body: 'Civic Health Network posted a new Health drive at Civic Health Annex.',
      timeAgo: '1h ago',
      type: NotificationType.newOpportunity,
      opportunityId: 'opp-4',
    ),
    const CommunityNotification(
      id: 'notif-3',
      title: 'Community Update: Pantry Restock',
      body: 'Priya Menon is looking for 4 volunteers for Sunday Community Pantry Restock.',
      timeAgo: '3h ago',
      type: NotificationType.update,
      opportunityId: 'opp-3',
    ),
    const CommunityNotification(
      id: 'notif-4',
      title: 'Welcome to Volenta',
      body: 'Your Greenview District volunteer profile is active and ready.',
      timeAgo: '1d ago',
      type: NotificationType.update,
      isRead: true,
    ),
  ];

  final List<ChatThread> _chatThreads = <ChatThread>[
    const ChatThread(
      id: 'thread-1',
      organizerName: 'Meera Nair',
      organization: 'Greenview Eco Circle',
      opportunityTitle: 'Weekend Lakefront Cleanup',
      isAuthorizedNgo: true,
      messages: <ChatMessage>[
        ChatMessage(
          id: 'msg-1',
          senderName: 'Meera Nair',
          senderRole: UserRole.ngo,
          text: 'Hi! Thanks for signing up for the Lakefront Cleanup this Saturday.',
          timestampLabel: '09:30 AM',
          isFromCurrentUser: false,
        ),
        ChatMessage(
          id: 'msg-2',
          senderName: 'Aarav Sharma',
          senderRole: UserRole.volunteer,
          text: 'Happy to help! Should we bring our own reusable gloves?',
          timestampLabel: '09:34 AM',
          isFromCurrentUser: true,
        ),
        ChatMessage(
          id: 'msg-3',
          senderName: 'Meera Nair',
          senderRole: UserRole.ngo,
          text: 'Gloves and sacks will be at the East Gate dock by 7:15 AM.',
          timestampLabel: '09:36 AM',
          isFromCurrentUser: false,
        ),
      ],
    ),
    const ChatThread(
      id: 'thread-2',
      organizerName: 'Rohan Patel',
      organization: 'Cedar Youth Hub',
      opportunityTitle: 'After-School STEM & Reading',
      isAuthorizedNgo: true,
      messages: <ChatMessage>[
        ChatMessage(
          id: 'msg-4',
          senderName: 'Rohan Patel',
          senderRole: UserRole.ngo,
          text: 'Welcome to the STEM & Reading mentor group for Sunday.',
          timestampLabel: 'Yesterday',
          isFromCurrentUser: false,
        ),
      ],
    ),
  ];

  final List<ManagedUser> _managedUsers = <ManagedUser>[
    const ManagedUser(
      id: 'usr-1',
      name: 'Aarav Sharma',
      email: 'aarav.sharma@volenta.org',
      role: UserRole.volunteer,
    ),
    const ManagedUser(
      id: 'usr-2',
      name: 'Ananya Rao',
      email: 'ananya.rao@volenta.org',
      role: UserRole.student,
    ),
    const ManagedUser(
      id: 'usr-3',
      name: 'Meera Nair',
      email: 'meera.nair@greenvieweco.org',
      role: UserRole.ngo,
    ),
  ];

  final List<ManagedNgo> _managedNgos = <ManagedNgo>[
    const ManagedNgo(
      id: 'ngo-1',
      name: 'Greenview Eco Circle',
      district: 'Greenview District',
      isVerified: true,
    ),
    const ManagedNgo(
      id: 'ngo-2',
      name: 'Cedar Youth Hub',
      district: 'Cedar District',
      isVerified: false,
    ),
  ];

  final List<ContentReport> _contentReports = <ContentReport>[
    const ContentReport(
      id: 'rep-1',
      title: 'Outdated Event Time Listed',
      reason: 'Venue schedule changed from 8 AM to 9 AM.',
      reportedBy: 'Rohan Patel',
    ),
    const ContentReport(
      id: 'rep-2',
      title: 'Duplicate Pantry Post',
      reason: 'Posted twice in Food Drive feed.',
      reportedBy: 'Priya Menon',
      isResolved: true,
    ),
  ];
  String _selectedCategory = 'All';
  String _selectedDateFilter = 'All Dates';
  String _selectedSkillFilter = 'All Skills';
  String _searchQuery = '';
  bool _isLoaded = false;

  CommunityMember get member => _member;
  String get selectedCategory => _selectedCategory;
  String get selectedDateFilter => _selectedDateFilter;
  String get selectedSkillFilter => _selectedSkillFilter;
  String get searchQuery => _searchQuery;
  bool get isLoaded => _isLoaded;

  static const List<String> dateFilterOptions = <String>[
    'All Dates',
    'This Weekend',
    'This Week',
    'Next Week',
  ];

  List<String> get skillFilterOptions {
    final skills = <String>{};
    for (final opp in _opportunities) {
      skills.addAll(opp.requiredSkills);
    }
    final sorted = skills.toList()..sort();
    return <String>['All Skills', ...sorted];
  }

  bool get hasActiveOpportunityFilters =>
      _selectedCategory != 'All' ||
      _selectedDateFilter != 'All Dates' ||
      _selectedSkillFilter != 'All Skills' ||
      _searchQuery.trim().isNotEmpty;

  List<CommunityPost> get filteredPosts {
    return _posts.where((post) {
      final matchesCategory =
          _selectedCategory == 'All' || post.category == _selectedCategory;
      final query = _searchQuery.trim().toLowerCase();
      final matchesQuery = query.isEmpty ||
          post.title.toLowerCase().contains(query) ||
          post.description.toLowerCase().contains(query) ||
          post.location.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  List<CommunityEvent> get events => List<CommunityEvent>.unmodifiable(_events);

  List<CommunityEvent> get environmentalEvents =>
      _events.where((e) => e.isEnvironmental).toList();

  List<CommunityEvent> get localVolunteeringEvents =>
      _events.where((e) => !e.isEnvironmental).toList();

  List<ChatThread> get chatThreads =>
      List<ChatThread>.unmodifiable(_chatThreads);

  List<ManagedUser> get managedUsers =>
      List<ManagedUser>.unmodifiable(_managedUsers);

  List<ManagedNgo> get managedNgos =>
      List<ManagedNgo>.unmodifiable(_managedNgos);

  List<ContentReport> get contentReports =>
      List<ContentReport>.unmodifiable(_contentReports);

  int get openReportsCount =>
      _contentReports.where((r) => !r.isResolved).length;

  int get verifiedNgosCount =>
      _managedNgos.where((n) => n.isVerified).length;

  void toggleUserActive(String id) {
    final index = _managedUsers.indexWhere((u) => u.id == id);
    if (index == -1) return;
    final nextActive = !_managedUsers[index].isActive;
    _managedUsers[index] = _managedUsers[index].copyWith(isActive: nextActive);
    notifyListeners();
    _firestore.updateUserStatus(id, nextActive);
  }

  void toggleNgoVerified(String id) {
    final index = _managedNgos.indexWhere((n) => n.id == id);
    if (index == -1) return;
    final nextVerified = !_managedNgos[index].isVerified;
    _managedNgos[index] =
        _managedNgos[index].copyWith(isVerified: nextVerified);
    notifyListeners();
    _firestore.updateNgoVerification(id, nextVerified);
  }

  void resolveReport(String id) {
    final index = _contentReports.indexWhere((r) => r.id == id);
    if (index == -1 || _contentReports[index].isResolved) return;
    _contentReports[index] = _contentReports[index].copyWith(isResolved: true);
    notifyListeners();
  }

  void deleteCommunityEvent(String id) {
    _events.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  ChatThread? chatThreadById(String id) {
    for (final thread in _chatThreads) {
      if (thread.id == id) return thread;
    }
    return null;
  }

  void sendChatMessage({
    required String threadId,
    required String text,
    required String senderName,
    required UserRole senderRole,
  }) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final index = _chatThreads.indexWhere((t) => t.id == threadId);
    if (index == -1) return;

    final now = DateTime.now();
    final hour12 = now.hour % 12 == 0 ? 12 : now.hour % 12;
    final minute = now.minute.toString().padLeft(2, '0');
    final period = now.hour >= 12 ? 'PM' : 'AM';
    final timestamp = '$hour12:$minute $period';

    final updatedMessages = <ChatMessage>[
      ..._chatThreads[index].messages,
      ChatMessage(
        id: 'msg-${now.microsecondsSinceEpoch}',
        senderName: senderName,
        senderRole: senderRole,
        text: trimmed,
        timestampLabel: timestamp,
        isFromCurrentUser: true,
      ),
    ];

    _chatThreads[index] = _chatThreads[index].copyWith(messages: updatedMessages);
    notifyListeners();
    _firestore.sendMessage(threadId: threadId, message: updatedMessages.last);
  }

  List<Opportunity> get allOpportunities =>
      List<Opportunity>.unmodifiable(_opportunities);

  List<OpportunityMatch> get matchedOpportunities =>
      _matchingService.matchOpportunities(
        member: _member,
        opportunities: _opportunities,
      );

  List<VolunteerApplication> get applications =>
      List<VolunteerApplication>.unmodifiable(_applications);

  List<Opportunity> get filteredOpportunities {
    return _opportunities.where((opp) {
      final matchesCategory =
          _selectedCategory == 'All' || opp.category == _selectedCategory;
      final matchesDate = _selectedDateFilter == 'All Dates' ||
          opp.dateBucket == _selectedDateFilter;
      final matchesSkill = _selectedSkillFilter == 'All Skills' ||
          opp.requiredSkills.contains(_selectedSkillFilter);
      final query = _searchQuery.trim().toLowerCase();
      final matchesQuery = query.isEmpty ||
          opp.title.toLowerCase().contains(query) ||
          opp.description.toLowerCase().contains(query) ||
          opp.location.toLowerCase().contains(query) ||
          opp.organization.toLowerCase().contains(query) ||
          opp.requiredSkills.any((s) => s.toLowerCase().contains(query));
      return matchesCategory && matchesDate && matchesSkill && matchesQuery;
    }).toList();
  }

  void setDateFilter(String date) {
    if (_selectedDateFilter == date) return;
    _selectedDateFilter = date;
    notifyListeners();
  }

  void setSkillFilter(String skill) {
    if (_selectedSkillFilter == skill) return;
    _selectedSkillFilter = skill;
    notifyListeners();
  }

  void clearOpportunityFilters() {
    _selectedCategory = 'All';
    _selectedDateFilter = 'All Dates';
    _selectedSkillFilter = 'All Skills';
    _searchQuery = '';
    notifyListeners();
  }

  void toggleSaveOpportunity(String id) {
    final index = _opportunities.indexWhere((opp) => opp.id == id);
    if (index == -1) return;
    final current = _opportunities[index];
    _opportunities[index] = current.copyWith(isSaved: !current.isSaved);
    notifyListeners();
  }

  Opportunity? opportunityById(String id) {
    for (final opp in _opportunities) {
      if (opp.id == id) return opp;
    }
    return null;
  }

  VolunteerApplication? applicationForOpportunity(String opportunityId) {
    for (final app in _applications) {
      if (app.opportunityId == opportunityId) return app;
    }
    return null;
  }

  void applyToOpportunity(String id) {
    final index = _opportunities.indexWhere((opp) => opp.id == id);
    if (index == -1) return;

    final opp = _opportunities[index];
    final existingIndex =
        _applications.indexWhere((app) => app.opportunityId == id);
    if (existingIndex != -1 &&
        _applications[existingIndex].status != ApplicationStatus.cancelled) {
      return;
    }

    _opportunities[index] = opp.copyWith(isApplied: true);
    final newApp = VolunteerApplication(
      id: 'app-${DateTime.now().millisecondsSinceEpoch}',
      opportunityId: opp.id,
      opportunityTitle: opp.title,
      organization: opp.organization,
      date: opp.date,
      location: opp.location,
      status: ApplicationStatus.pending,
      appliedAtLabel: 'Just now',
    );

    if (existingIndex != -1) {
      _applications[existingIndex] = newApp;
    } else {
      _applications.insert(0, newApp);
    }

    _member = _member.copyWith(eventsAttended: _member.eventsAttended + 1);
    _addNotification(
      title: 'Activity Reminder: ${opp.title}',
      body: 'Scheduled for ${opp.date} at ${opp.location}.',
      type: NotificationType.reminder,
      opportunityId: opp.id,
    );
    notifyListeners();
    _firestore.createApplication(newApp);
  }

  bool cancelApplication(String applicationId) {
    final appIndex = _applications.indexWhere((a) => a.id == applicationId);
    if (appIndex == -1) return false;

    final current = _applications[appIndex];
    if (!current.status.canCancel) return false;

    _applications[appIndex] = current.copyWith(status: ApplicationStatus.cancelled);

    final oppIndex =
        _opportunities.indexWhere((o) => o.id == current.opportunityId);
    if (oppIndex != -1) {
      _opportunities[oppIndex] = _opportunities[oppIndex].copyWith(isApplied: false);
    }

    if (_member.eventsAttended > 0) {
      _member = _member.copyWith(eventsAttended: _member.eventsAttended - 1);
    }
    notifyListeners();
    _firestore.updateApplicationStatus(applicationId, ApplicationStatus.cancelled);
    return true;
  }

  void createOpportunity({
    required String title,
    required String location,
    required String date,
    required String dateBucket,
    required String description,
    required String category,
    required String organization,
    required List<String> requiredSkills,
  }) {
    final newOpp = Opportunity(
      id: 'opp-${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      imageLabel: '$category Drive',
      location: location.trim(),
      date: date.trim(),
      dateBucket: dateBucket,
      description: description.trim(),
      category: category,
      organization: organization.trim(),
      organizationAbout:
          'Verified Volenta partner organizing local $category initiatives.',
      organizationContact: 'contact@volenta.org',
      requiredSkills:
          requiredSkills.isEmpty ? const <String>['Teamwork'] : requiredSkills,
    );
    _opportunities.insert(0, newOpp);
    _addNotification(
      title: 'New Opportunity: ${newOpp.title}',
      body: '${newOpp.organization} needs volunteers at ${newOpp.location}.',
      type: NotificationType.newOpportunity,
      opportunityId: newOpp.id,
    );
    notifyListeners();
    _firestore.createOpportunity(newOpp);
  }

  void updateOpportunity({
    required String id,
    required String title,
    required String location,
    required String date,
    required String dateBucket,
    required String description,
    required String category,
    required String organization,
    required List<String> requiredSkills,
  }) {
    final index = _opportunities.indexWhere((opp) => opp.id == id);
    if (index == -1) return;
    final current = _opportunities[index];
    final updated = Opportunity(
      id: current.id,
      title: title.trim(),
      imageLabel: current.imageLabel,
      location: location.trim(),
      date: date.trim(),
      dateBucket: dateBucket,
      description: description.trim(),
      category: category,
      organization: organization.trim(),
      organizationAbout: current.organizationAbout,
      organizationContact: current.organizationContact,
      requiredSkills:
          requiredSkills.isEmpty ? const <String>['Teamwork'] : requiredSkills,
      isSaved: current.isSaved,
      isApplied: current.isApplied,
    );
    _opportunities[index] = updated;
    notifyListeners();
    _firestore.updateOpportunity(updated);
  }

  void deleteOpportunity(String id) {
    _opportunities.removeWhere((opp) => opp.id == id);
    _applications.removeWhere((app) => app.opportunityId == id);
    notifyListeners();
    _firestore.deleteOpportunity(id);
  }

  void updateApplicationStatus(String applicationId, ApplicationStatus status) {
    final index = _applications.indexWhere((app) => app.id == applicationId);
    if (index == -1) return;
    final app = _applications[index];
    _applications[index] = app.copyWith(status: status);
    _addNotification(
      title: 'Application ${status.label}: ${app.opportunityTitle}',
      body: 'Your status for ${app.organization} is now ${status.label}.',
      type: NotificationType.update,
      opportunityId: app.opportunityId,
    );
    notifyListeners();
    _firestore.updateApplicationStatus(applicationId, status);
  }

  void _addNotification({
    required String title,
    required String body,
    required NotificationType type,
    String? opportunityId,
  }) {
    final notif = CommunityNotification(
      id: 'notif-${DateTime.now().microsecondsSinceEpoch}',
      title: title,
      body: body,
      timeAgo: 'Just now',
      type: type,
      opportunityId: opportunityId,
    );
    _notifications.insert(0, notif);
    _firestore.createNotification(notif);
  }

  List<CommunityNotification> get notifications =>
      List<CommunityNotification>.unmodifiable(_notifications);

  int get unreadNotificationsCount =>
      _notifications.where((n) => !n.isRead).length;

  int get joinedEventsCount => _events.where((e) => e.isJoined).length;

  void markNotificationRead(String id) {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index == -1 || _notifications[index].isRead) return;
    _notifications[index] = _notifications[index].copyWith(isRead: true);
    notifyListeners();
    _firestore.markNotificationRead(id);
  }

  void markAllNotificationsRead() {
    var changed = false;
    for (var i = 0; i < _notifications.length; i++) {
      if (!_notifications[i].isRead) {
        _notifications[i] = _notifications[i].copyWith(isRead: true);
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }

  /// Hydrates persisted likes, RSVPs, profile, and user-created posts.
  Future<void> loadSavedState() async {
    final savedMember = await _service.loadMemberProfile();
    if (savedMember != null) {
      _member = savedMember;
    }

    final custom = await _service.loadCustomPosts();
    final likedIds = await _service.loadLikedPostIds();
    final joinedIds = await _service.loadJoinedEventIds();

    _customPosts
      ..clear()
      ..addAll(custom);

    final combined = <CommunityPost>[..._customPosts, ..._service.getSeedPosts()];
    _posts = combined.map((post) {
      final liked = likedIds.contains(post.id);
      return post.copyWith(
        isLiked: liked,
        likesCount: post.likesCount + (liked && !post.isLiked ? 1 : 0),
      );
    }).toList();

    _events = _service.getSeedEvents().map((event) {
      final joined = joinedIds.contains(event.id);
      return event.copyWith(
        isJoined: joined,
        volunteersJoined: event.volunteersJoined + (joined ? 1 : 0),
      );
    }).toList();

    _isLoaded = true;
    notifyListeners();
  }

  void setCategory(String category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> toggleLikePost(String postId) async {
    final index = _posts.indexWhere((post) => post.id == postId);
    if (index == -1) return;

    final current = _posts[index];
    final nextLiked = !current.isLiked;
    _posts[index] = current.copyWith(
      isLiked: nextLiked,
      likesCount: nextLiked ? current.likesCount + 1 : current.likesCount - 1,
    );
    notifyListeners();

    final likedIds = _posts.where((p) => p.isLiked).map((p) => p.id).toSet();
    await _service.saveLikedPostIds(likedIds);
  }

  Future<void> addPost({
    required String title,
    required String description,
    required String category,
    required String location,
  }) async {
    final newPost = CommunityPost(
      id: 'post-${DateTime.now().millisecondsSinceEpoch}',
      authorName: _member.name,
      authorRole: _member.role,
      title: title.trim(),
      description: description.trim(),
      category: category,
      location: location.trim(),
      timeAgo: 'Just now',
      likesCount: 1,
      isLiked: true,
      commentsCount: 0,
    );

    _customPosts.insert(0, newPost);
    _posts.insert(0, newPost);
    _member = _member.copyWith(postsShared: _member.postsShared + 1);
    notifyListeners();

    await _service.saveCustomPosts(_customPosts);
    final likedIds = _posts.where((p) => p.isLiked).map((p) => p.id).toSet();
    await _service.saveLikedPostIds(likedIds);
  }

  Future<void> toggleJoinEvent(String eventId) async {
    final index = _events.indexWhere((event) => event.id == eventId);
    if (index == -1) return;

    final current = _events[index];
    final nextJoined = !current.isJoined;
    _events[index] = current.copyWith(
      isJoined: nextJoined,
      volunteersJoined:
          nextJoined ? current.volunteersJoined + 1 : current.volunteersJoined - 1,
    );
    _member = _member.copyWith(
      eventsAttended:
          nextJoined ? _member.eventsAttended + 1 : _member.eventsAttended - 1,
    );
    notifyListeners();

    final joinedIds = _events.where((e) => e.isJoined).map((e) => e.id).toSet();
    await _service.saveJoinedEventIds(joinedIds);
  }

  Future<void> updateMemberProfile({
    required String name,
    required String email,
    required String phone,
    required String neighborhood,
    required String photoPreset,
    required List<String> skills,
    required List<String> interests,
  }) async {
    _member = _member.copyWith(
      name: name.trim(),
      email: email.trim(),
      phone: phone.trim(),
      neighborhood: neighborhood.trim(),
      photoPreset: photoPreset,
      skills: skills,
      interests: interests,
    );
    notifyListeners();
    await _service.saveMemberProfile(_member);
    await _firestore.upsertUserProfile('current-user', _member);
  }
}
