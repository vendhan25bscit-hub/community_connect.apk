import '../models/community_member.dart';
import '../models/opportunity.dart';

/// Scored recommendation pairing an [Opportunity] with match reasons.
class OpportunityMatch {
  const OpportunityMatch({
    required this.opportunity,
    required this.score,
    required this.matchedSkills,
    required this.matchedInterest,
    required this.matchedLocation,
    required this.reasons,
  });

  final Opportunity opportunity;
  final int score;
  final List<String> matchedSkills;
  final bool matchedInterest;
  final bool matchedLocation;
  final List<String> reasons;
}

/// Recommends volunteer opportunities ranked by user skills, interests, and location.
class MatchingService {
  const MatchingService();

  List<OpportunityMatch> matchOpportunities({
    required CommunityMember member,
    required List<Opportunity> opportunities,
  }) {
    final userSkills = member.skills.map((s) => s.trim().toLowerCase()).toSet();
    final userInterests = member.interests.map((i) => i.trim().toLowerCase()).toSet();
    final locationTokens = member.neighborhood
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((t) => t.length > 2 && t != 'district' && t != 'city')
        .toSet();

    final matches = opportunities.map((opp) {
      final matchedSkills = opp.requiredSkills
          .where((s) => userSkills.contains(s.trim().toLowerCase()))
          .toList();
      final matchedInterest =
          userInterests.contains(opp.category.trim().toLowerCase());

      final oppLocationText =
          '${opp.location} ${opp.organization}'.toLowerCase();
      final matchedLocation =
          locationTokens.any((token) => oppLocationText.contains(token));

      var score = 0;
      if (opp.requiredSkills.isNotEmpty && matchedSkills.isNotEmpty) {
        final ratio = matchedSkills.length / opp.requiredSkills.length;
        score += (ratio * 50).round();
      }
      if (matchedInterest) score += 30;
      if (matchedLocation) score += 20;

      final reasons = <String>[
        if (matchedSkills.isNotEmpty) 'Skill: ${matchedSkills.join(', ')}',
        if (matchedInterest) 'Interest: ${opp.category}',
        if (matchedLocation) 'Near ${member.neighborhood}',
      ];

      return OpportunityMatch(
        opportunity: opp,
        score: score.clamp(0, 100),
        matchedSkills: matchedSkills,
        matchedInterest: matchedInterest,
        matchedLocation: matchedLocation,
        reasons: reasons,
      );
    }).toList();

    matches.sort((a, b) => b.score.compareTo(a.score));
    return matches;
  }
}
