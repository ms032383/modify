import 'package:modify/Models/model.dart';
import 'package:modify/Service/analytics_service.dart';

class RecommendationEngine {
  static List<String> generateRecommendations(List<MoodEntry> entries, String currentMood) {
    List<String> recommendations = [];

    if (entries.isEmpty) {
      return _getGeneralRecommendations(currentMood);
    }

    // Analyze patterns
    Map<String, dynamic> insights = AnalyticsService.generateMoodInsights(entries);

    // Add general recommendations based on current mood
    recommendations.addAll(_getGeneralRecommendations(currentMood));

    // Add personalized recommendations based on historical data
    if (insights.isNotEmpty) {
      recommendations.addAll(_getPersonalizedRecommendations(insights));
    }

    return recommendations;
  }

  static List<String> _getGeneralRecommendations(String mood) {
    switch (mood.toLowerCase()) {
      case 'happy':
        return [
          "Great to see you're feeling happy! Consider journaling about what made you happy today.",
          "Share your positive energy with someone else - it might make their day better too!",
          "Take a moment to appreciate this feeling and store it in your memory bank for tougher days."
        ];
      case 'calm':
        return [
          "Enjoy this peaceful state. Consider a mindfulness meditation to extend this calm feeling.",
          "Calm moments are perfect for reflection. Think about what brought you to this state.",
          "Use this tranquility to engage in a creative activity you enjoy."
        ];
      case 'energetic':
        return [
          "Channel this energy into physical activity or a productive project!",
          "Your energy is contagious - consider socializing or helping others with your vigor.",
          "Plan something active for today to make the most of this energetic mood."
        ];
      case 'anxious':
        return [
          "Try a breathing exercise: 4-7-8 technique (inhale 4s, hold 7s, exhale 8s).",
          "Write down what's making you anxious. Often, putting it on paper reduces its power.",
          "Take a short walk outside. Changing your environment can help reset your anxiety."
        ];
      case 'sad':
        return [
          "Be gentle with yourself today. It's okay to not be okay.",
          "Reach out to someone you trust. You don't have to go through this alone.",
          "Engage in a small, comforting activity like listening to music or making tea."
        ];
      default:
        return [
          "Consider taking a few moments for deep breathing to center yourself.",
          "A short walk outside might help shift your perspective.",
          "Hydration can affect mood - have you had enough water today?"
        ];
    }
  }

  static List<String> _getPersonalizedRecommendations(Map<String, dynamic> insights) {
    List<String> personalized = [];

    // Example personalized recommendations based on data patterns
    if (insights['correlations'] != null) {
      Map<String, double> correlations = insights['correlations'] as Map<String, double>;

      // Use null-safe access with ! operator
      final sleepImpact = correlations['Sleep Impact'];
      if (sleepImpact != null && sleepImpact < 5) {
        personalized.add("Your data shows sleep quality significantly affects your mood. Consider improving your sleep routine.");
      }

      final activityImpact = correlations['Activity Impact'];
      if (activityImpact != null && activityImpact > 6) {
        personalized.add("Physical activity seems to boost your mood. Try to incorporate movement into your daily routine.");
      }

      final stressImpact = correlations['Stress Impact'];
      if (stressImpact != null && stressImpact > 7) {
        personalized.add("Your mood is strongly influenced by stress levels. Try stress-management techniques like meditation.");
      }
    }

    if (insights['weeklyPatterns'] != null) {
      Map<String, int> patterns = insights['weeklyPatterns'] as Map<String, int>;

      // Find the day with the lowest mood entries (potential pattern)
      String lowestDay = patterns.entries.reduce((a, b) => a.value < b.value ? a : b).key;

      // Only suggest if there's a significant pattern (at least 3 entries difference)
      String highestDay = patterns.entries.reduce((a, b) => a.value > b.value ? a : b).key;

      if (patterns[lowestDay]! < patterns[highestDay]! - 3) {
        personalized.add("Your data suggests $lowestDay might be challenging. Plan something enjoyable for that day.");
      }
    }

    // Add recommendations based on mood frequency
    if (insights['moodFrequency'] != null) {
      Map<String, int> moodFrequency = insights['moodFrequency'] as Map<String, int>;

      // Check if user has frequent low moods
      final sadCount = moodFrequency['sad'] ?? 0;
      final anxiousCount = moodFrequency['anxious'] ?? 0;
      final totalEntries = insights['totalEntries'] as int? ?? 1;

      if ((sadCount + anxiousCount) / totalEntries > 0.5) {
        personalized.add("You've been experiencing more challenging moods lately. Consider talking to a mental health professional for support.");
      }

      // Check for positive mood patterns
      final happyCount = moodFrequency['happy'] ?? 0;
      final calmCount = moodFrequency['calm'] ?? 0;

      if ((happyCount + calmCount) / totalEntries > 0.7) {
        personalized.add("You maintain positive moods well! Reflect on what habits contribute to this and keep them up.");
      }
    }

    return personalized;
  }
}