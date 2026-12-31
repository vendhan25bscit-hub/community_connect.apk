import 'package:flutter/foundation.dart';

import '../models/community_event.dart';
import '../models/community_member.dart';
import '../models/community_post.dart';
import '../services/community_service.dart';

/// State container for Volenta community feed, events, and member actions.
class CommunityProvider extends ChangeNotifier {
  CommunityProvider({CommunityService? service})
      : _service = service ?? CommunityService() {
    _posts = List<CommunityPost>.from(_service.getSeedPosts());
    _events = List<CommunityEvent>.from(_service.getSeedEvents());
    _member = _service.getCurrentMember();
  }

  final CommunityService _service;

  late CommunityMember _member;
  List<CommunityPost> _posts = <CommunityPost>[];
  final List<CommunityPost> _customPosts = <CommunityPost>[];
  List<CommunityEvent> _events = <CommunityEvent>[];
  String _selectedCategory = 'All';
  String _searchQuery = '';
  bool _isLoaded = false;

  CommunityMember get member => _member;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  bool get isLoaded => _isLoaded;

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

  int get joinedEventsCount => _events.where((e) => e.isJoined).length;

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
  }
}
