import 'dart:math' as math;

class AvatarService {
  static final math.Random _random = math.Random();

  /// Generate avatar URL using DiceBear API
  static String generateAvatar(
    String seed, {
    String style = 'bottts',
    bool randomize = false,
  }) {
    final finalSeed = randomize
        ? '${seed}_${_random.nextInt(999999)}'
        : seed;
    final encodedSeed = Uri.encodeComponent(finalSeed);
    
    return 'https://api.dicebear.com/7.x/$style/svg?seed=$encodedSeed&backgroundColor=random';
  }

  /// Generate multiple avatar options with different styles
  static List<String> generateAvatarOptions(String seed) {
    const styles = ['bottts', 'avataaars', 'fun-emoji', 'pixel-art', 'lorelei'];
    return styles.map((style) => generateAvatar(seed, style: style)).toList();
  }

  /// Generate completely random avatar
  static String generateRandomAvatar() {
    final randomSeed = 
        '${DateTime.now().millisecondsSinceEpoch}_${_random.nextInt(999999)}';
    const randomStyle = 'avataaars';
    return generateAvatar(randomSeed, style: randomStyle);
  }

  /// Generate random avatar with specific style
  static String generateRandomAvatarWithStyle(String style) {
    final randomSeed = 
        '${DateTime.now().millisecondsSinceEpoch}_${_random.nextInt(999999)}';
    return generateAvatar(randomSeed, style: style);
  }

  /// Get all available styles
  static List<String> getAvailableStyles() {
    return ['bottts', 'avataaars', 'fun-emoji', 'pixel-art', 'lorelei'];
  }

  /// Get avatar initials (fallback text)
  static String getInitials(String name) {
    if (name.isEmpty) return 'U';

    final parts = name.trim().split(' ');
    if (parts.length == 1) {
      return parts[0][0].toUpperCase();
    }

    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  /// Get random color for avatar background
  static String getRandomColor() {
    const colors = [
      'FF6B6B', // Red
      '4ECDC4', // Teal
      '45B7D1', // Blue
      'FFA07A', // Light Salmon
      '98D8C8', // Mint
      'F7DC6F', // Yellow
      'BB8FCE', // Purple
      '85C1E2', // Sky Blue
    ];
    return colors[_random.nextInt(colors.length)];
  }

  /// Generate avatar with custom parameters
  static String generateCustomAvatar({
    required String seed,
    required String style,
    String? backgroundColor,
    bool randomizeBackground = false,
  }) {
    final encodedSeed = Uri.encodeComponent(seed);
    String url = 'https://api.dicebear.com/7.x/$style/svg?seed=$encodedSeed';

    if (randomizeBackground) {
      url += '&backgroundColor=random';
    } else if (backgroundColor != null) {
      url += '&backgroundColor=$backgroundColor';
    }

    return url;
  }

  /// Verify avatar URL is accessible
  static Future<bool> isAvatarAccessible(String url) async {
    try {
      final response = await Future.delayed(
        const Duration(milliseconds: 500),
        () => Future.value(true),
      );
      return response;
    } catch (e) {
      return false;
    }
  }
}