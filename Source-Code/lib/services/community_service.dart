import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/community_event.dart';
import '../models/community_member.dart';
import '../models/community_post.dart';
import '../models/opportunity.dart';

/// Handles seeded community data and local persistence via [SharedPreferences].
class CommunityService {
  static const String _postsKey = 'volenta_custom_posts';
  static const String _likedIdsKey = 'volenta_liked_post_ids';
  static const String _joinedEventIdsKey = 'volenta_joined_event_ids';
  static const String _memberProfileKey = 'volenta_member_profile';

  CommunityMember getCurrentMember() {
    return const CommunityMember(
      name: 'Aarav Sharma',
      role: 'Neighborhood Coordinator',
      neighborhood: 'Greenview District',
      email: 'aarav.sharma@volenta.org',
      phone: '+91 98765 43210',
      photoPreset: 'cobalt',
      skills: <String>['First Aid', 'Event Coordination', 'Tutoring'],
      interests: <String>['Cleanups', 'Education', 'Food Drive'],
      hoursVolunteered: 24,
      eventsAttended: 6,
      postsShared: 3,
    );
  }

  List<CommunityPost> getSeedPosts() {
    return const <CommunityPost>[
      CommunityPost(
        id: 'post-1',
        authorName: 'Meera Nair',
        authorRole: 'Cleanups Lead',
        title: 'Weekend Lakefront Cleanup',
        description:
            'We are meeting at the East Gate boat dock at 7:30 AM. Gloves, reusable sacks, and hydration stations will be provided.',
        category: 'Cleanups',
        location: 'East Lakefront Park',
        timeAgo: '2h ago',
        likesCount: 18,
        commentsCount: 5,
      ),
      CommunityPost(
        id: 'post-2',
        authorName: 'Rohan Patel',
        authorRole: 'Mutual Aid Volunteer',
        title: 'Spare Study Books for Class 8–10',
        description:
            'Sorted 30+ science and math textbooks in great condition. Happy to drop them off at the Community Library or nearby homes.',
        category: 'Education',
        location: 'Cedar Street Library',
        timeAgo: '5h ago',
        likesCount: 27,
        commentsCount: 9,
      ),
      CommunityPost(
        id: 'post-3',
        authorName: 'Priya Menon',
        authorRole: 'Pantry Organizer',
        title: 'Sunday Community Pantry Restock',
        description:
            'Looking for 4 volunteers with bikes or cars to help deliver fresh produce boxes to senior residents in Block C.',
        category: 'Food Drive',
        location: 'Maple Community Hall',
        timeAgo: '1d ago',
        likesCount: 34,
        commentsCount: 11,
      ),
      CommunityPost(
        id: 'post-4',
        authorName: 'Dr. Kabir Verma',
        authorRole: 'Health Volunteer',
        title: 'Free Blood Pressure & Wellness Camp',
        description:
            'Walk-in checkups and nutrition guidance this Saturday morning. Bring elderly family members—wheelchair access available.',
        category: 'Health',
        location: 'Civic Health Annex',
        timeAgo: '2d ago',
        likesCount: 41,
        commentsCount: 7,
      ),
    ];
  }

  List<CommunityEvent> getSeedEvents() {
    return const <CommunityEvent>[
      CommunityEvent(
        id: 'evt-1',
        title: 'Lakefront Trail & Shore Cleanup',
        organizer: 'Greenview Eco Circle',
        category: 'Cleanups',
        dateLabel: 'Sat, 7:30 AM',
        location: 'East Lakefront Park',
        volunteersJoined: 14,
        volunteersNeeded: 20,
        isEnvironmental: true,
      ),
      CommunityEvent(
        id: 'evt-4',
        title: 'Urban Tree Canopy Planting',
        organizer: 'Greenview Eco Circle',
        category: 'Cleanups',
        dateLabel: 'Sun, 8:00 AM',
        location: 'North Ridge Park',
        volunteersJoined: 12,
        volunteersNeeded: 18,
        isEnvironmental: true,
      ),
      CommunityEvent(
        id: 'evt-2',
        title: 'After-School Reading Mentors',
        organizer: 'Cedar Youth Hub',
        category: 'Education',
        dateLabel: 'Sun, 4:00 PM',
        location: 'Cedar Street Library',
        volunteersJoined: 8,
        volunteersNeeded: 12,
      ),
      CommunityEvent(
        id: 'evt-3',
        title: 'Neighborhood Pantry Packing',
        organizer: 'Volenta Mutual Aid',
        category: 'Food Drive',
        dateLabel: 'Wed, 6:00 PM',
        location: 'Maple Community Hall',
        volunteersJoined: 11,
        volunteersNeeded: 15,
      ),
    ];
  }

  List<Opportunity> getSeedOpportunities() {
    return const <Opportunity>[
      Opportunity(
        id: 'opp-1',
        title: 'Weekend Lakefront Cleanup',
        imageLabel: 'Lakefront Restoration',
        location: 'East Lakefront Park',
        date: 'Sat, Jan 3 • 7:30 AM',
        dateBucket: 'This Weekend',
        description:
            'Help clear shoreline litter and sort recyclables with gloves and eco-sacks provided.',
        category: 'Cleanups',
        organization: 'Greenview Eco Circle',
        organizationAbout:
            'Resident-led environmental group restoring local parks, lakes, and green trails.',
        organizationContact: 'hello@greenvieweco.org',
        requiredSkills: <String>['Teamwork', 'First Aid'],
      ),
      Opportunity(
        id: 'opp-2',
        title: 'After-School STEM & Reading',
        imageLabel: 'Youth Learning Hub',
        location: 'Cedar Street Library',
        date: 'Sun, Jan 4 • 4:00 PM',
        dateBucket: 'This Weekend',
        description:
            'Mentor middle-school students in reading comprehension and foundational math.',
        category: 'Education',
        organization: 'Cedar Youth Hub',
        organizationAbout:
            'Community learning center offering free tutoring and library programs for students.',
        organizationContact: 'mentors@cedaryouth.org',
        requiredSkills: <String>['Tutoring', 'Communication'],
      ),
      Opportunity(
        id: 'opp-3',
        title: 'Community Pantry Produce Drive',
        imageLabel: 'Neighborhood Food Aid',
        location: 'Maple Community Hall',
        date: 'Wed, Jan 7 • 6:00 PM',
        dateBucket: 'This Week',
        description:
            'Pack and deliver fresh produce boxes to senior residents across Block C.',
        category: 'Food Drive',
        organization: 'Volenta Mutual Aid',
        organizationAbout:
            'Neighborhood mutual-aid network coordinating weekly groceries for families and seniors.',
        organizationContact: 'aid@volenta.org',
        requiredSkills: <String>['Logistics', 'Teamwork'],
      ),
      Opportunity(
        id: 'opp-4',
        title: 'Senior Wellness & BP Camp',
        imageLabel: 'Community Health Camp',
        location: 'Civic Health Annex',
        date: 'Sat, Jan 10 • 9:00 AM',
        dateBucket: 'Next Week',
        description:
            'Assist nurses with check-in, hydration desks, and accessibility support for seniors.',
        category: 'Health',
        organization: 'Civic Health Network',
        organizationAbout:
            'Local healthcare volunteers hosting free preventive wellness and screening camps.',
        organizationContact: 'care@civichealth.org',
        requiredSkills: <String>['First Aid', 'Communication'],
      ),
    ];
  }

  Future<List<CommunityPost>> loadCustomPosts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getStringList(_postsKey) ?? const <String>[];
      return raw
          .map((item) => CommunityPost.fromJson(jsonDecode(item) as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return <CommunityPost>[];
    }
  }

  Future<void> saveCustomPosts(List<CommunityPost> customPosts) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = customPosts.map((post) => jsonEncode(post.toJson())).toList();
      await prefs.setStringList(_postsKey, encoded);
    } catch (_) {
      // Persistence is best-effort in environments without platform channels.
    }
  }

  Future<Set<String>> loadLikedPostIds() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return (prefs.getStringList(_likedIdsKey) ?? const <String>[]).toSet();
    } catch (_) {
      return <String>{};
    }
  }

  Future<void> saveLikedPostIds(Set<String> ids) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_likedIdsKey, ids.toList());
    } catch (_) {}
  }

  Future<Set<String>> loadJoinedEventIds() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return (prefs.getStringList(_joinedEventIdsKey) ?? const <String>[]).toSet();
    } catch (_) {
      return <String>{};
    }
  }

  Future<void> saveJoinedEventIds(Set<String> ids) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_joinedEventIdsKey, ids.toList());
    } catch (_) {}
  }

  Future<CommunityMember?> loadMemberProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_memberProfileKey);
      if (raw == null || raw.isEmpty) return null;
      return CommunityMember.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveMemberProfile(CommunityMember member) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_memberProfileKey, jsonEncode(member.toJson()));
    } catch (_) {}
  }
}
