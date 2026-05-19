class QuotesData {
  static final List<Map<String, String>> quotes = [
    {
      'bangla': 'After every storm comes peaceful winds',
      'english': 'After every storm comes peaceful winds'
    },
    {
      'bangla': 'Sharing your feelings lightens the heart',
      'english': 'Sharing your feelings lightens the heart'
    },
    {
      'bangla': 'Today\'s struggle is tomorrow\'s strength',
      'english': 'Today\'s struggle is tomorrow\'s strength'
    },
    {
      'bangla': 'You are not alone, we are together',
      'english': 'You are not alone, we are together'
    },
    {
      'bangla': 'Life is a journey, not a destination',
      'english': 'Life is a journey, not a destination'
    },
    {
      'bangla': 'Every sunrise brings new possibilities',
      'english': 'Every sunrise brings new possibilities'
    },
    {
      'bangla': 'Admitting weakness is a sign of courage',
      'english': 'Admitting weakness is a sign of courage'
    },
    {
      'bangla': 'Breathe in, let go, move forward',
      'english': 'Breathe in, let go, move forward'
    },
    {
      'bangla': 'Better days will come, keep faith',
      'english': 'Better days will come, keep faith'
    },
    {
      'bangla': 'Every step takes you forward',
      'english': 'Every step takes you forward'
    },
    {
      'bangla': 'Learn to forgive yourself',
      'english': 'Learn to forgive yourself'
    },
    {
      'bangla': 'Taking rest is also a strength',
      'english': 'Taking rest is also a strength'
    },
    {
      'bangla': 'You are good enough, believe it',
      'english': 'You are good enough, believe it'
    },
    {
      'bangla': 'Crying is not weakness',
      'english': 'Crying is not weakness'
    },
    {
      'bangla': 'Rest today, restart tomorrow',
      'english': 'Rest today, restart tomorrow'
    },
    {
      'bangla': 'Small steps also reach goals',
      'english': 'Small steps also reach goals'
    },
    {
      'bangla': 'Self-care is not selfishness',
      'english': 'Self-care is not selfishness'
    },
    {
      'bangla': 'Every moment is a chance to restart',
      'english': 'Every moment is a chance to restart'
    },
    {
      'bangla': 'Peace of mind is the greatest wealth',
      'english': 'Peace of mind is the greatest wealth'
    },
    {
      'bangla': 'You are trying, that is enough',
      'english': 'You are trying, that is enough'
    },
    {
      'bangla': 'Darkness makes us value the light',
      'english': 'Darkness makes us value the light'
    },
    {
      'bangla': 'Don\'t give up, you can do this',
      'english': 'Don\'t give up, you can do this'
    },
    {
      'bangla': 'Every failure is a learning opportunity',
      'english': 'Every failure is a learning opportunity'
    },
    {
      'bangla': 'Feeling down is normal, this too shall pass',
      'english': 'Feeling down is normal, this too shall pass'
    },
    {
      'bangla': 'Be kind to yourself',
      'english': 'Be kind to yourself'
    },
    {
      'bangla': 'Today\'s pain is tomorrow\'s victory',
      'english': 'Today\'s pain is tomorrow\'s victory'
    },
    {
      'bangla': 'Time heals all wounds',
      'english': 'Time heals all wounds'
    },
    {
      'bangla': 'Your story is unique and valuable',
      'english': 'Your story is unique and valuable'
    },
    {
      'bangla': 'Every day is a new beginning',
      'english': 'Every day is a new beginning'
    },
    {
      'bangla': 'What you feel is valid',
      'english': 'What you feel is valid'
    },
    {
      'bangla': 'Progress over perfection',
      'english': 'Progress over perfection'
    },
    {
      'bangla': 'Your mental health matters',
      'english': 'Your mental health matters'
    },
    {
      'bangla': 'Mistakes don\'t define you',
      'english': 'Mistakes don\'t define you'
    },
    {
      'bangla': 'You deserve happiness',
      'english': 'You deserve happiness'
    },
    {
      'bangla': 'Growth happens outside comfort zone',
      'english': 'Growth happens outside comfort zone'
    },
    {
      'bangla': 'Your voice matters',
      'english': 'Your voice matters'
    },
    {
      'bangla': 'Hope is always there',
      'english': 'Hope is always there'
    },
    {
      'bangla': 'You are stronger than you think',
      'english': 'You are stronger than you think'
    },
    {
      'bangla': 'Change takes time, be patient',
      'english': 'Change takes time, be patient'
    },
    {
      'bangla': 'Embrace your imperfections',
      'english': 'Embrace your imperfections'
    },
  ];

  /// Get quote based on day of year
  static Map<String, String> getDailyQuote() {
    final dayOfYear = DateTime.now().difference(
        DateTime(DateTime.now().year, 1, 1)
    ).inDays;

    return quotes[dayOfYear % quotes.length];
  }

  /// Get random quote
  static Map<String, String> getRandomQuote() {
    final randomQuotes = List<Map<String, String>>.from(quotes);
    randomQuotes.shuffle();
    return randomQuotes.first;
  }

  /// Get quote by index
  static Map<String, String> getQuote(int index) {
    return quotes[index % quotes.length];
  }
}