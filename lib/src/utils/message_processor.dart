import '../constants/keywords.dart';

/// Utility class for processing SMS messages
class MessageProcessor {
  /// Checks if a value is numeric
  static bool isNumber(dynamic val) {
    if (val == null) return false;
    return double.tryParse(val.toString()) != null;
  }

  /// Trims leading and trailing non-numeric characters
  static String trimLeadingAndTrailingChars(String str) {
    if (str.isEmpty) return str;

    final first = str[0];
    final last = str[str.length - 1];

    String finalStr = !isNumber(last) ? str.substring(0, str.length - 1) : str;
    finalStr = !isNumber(first) ? finalStr.substring(1) : finalStr;

    return finalStr;
  }

  /// Extracts account number from bonded string (e.g., "ac1234" -> "1234")
  static String extractBondedAccountNo(String accountNo) {
    final strippedAccountNo = accountNo.replaceAll('ac', '');
    return isNumber(strippedAccountNo) ? strippedAccountNo : '';
  }

  /// Processes a message string into an array of words
  static List<String> processMessage(String message) {
    // Convert to lower case
    String messageStr = message.toLowerCase();

    // Remove special characters and normalize
    messageStr = messageStr.replaceAll('!', '');
    messageStr = messageStr.replaceAll(':', ' ');
    messageStr = messageStr.replaceAll('/', '');
    messageStr = messageStr.replaceAll('=', ' ');
    messageStr = messageStr.replaceAll(RegExp(r'[{}]'), ' ');
    messageStr = messageStr.replaceAll('\n', ' ');
    messageStr = messageStr.replaceAll('\r', ' ');
    messageStr = messageStr.replaceAll('ending ', '');
    messageStr = messageStr.replaceAll(RegExp(r'x|[*]'), '');
    messageStr = messageStr.replaceAll('is ', '');
    messageStr = messageStr.replaceAll('with ', '');
    messageStr = messageStr.replaceAll('no. ', '');

    // Replace all account variations with 'ac'
    messageStr = messageStr.replaceAll(
      RegExp(r'\bac\b|\bacct\b|\baccount\b'),
      'ac',
    );

    // Replace currency keywords
    messageStr = messageStr.replaceAll(RegExp(r'rs(?=\w)'), 'rs. ');
    messageStr = messageStr.replaceAll('rs ', 'rs. ');
    messageStr = messageStr.replaceAll(RegExp(r'inr(?=\w)'), 'rs. ');
    messageStr = messageStr.replaceAll('inr ', 'rs. ');
    messageStr = messageStr.replaceAll('rs. ', 'rs.');
    messageStr = messageStr.replaceAll(RegExp(r'rs\.(?=\w)'), 'rs. ');

    // Replace transaction keywords
    messageStr = messageStr.replaceAll('debited', ' debited ');
    messageStr = messageStr.replaceAll('credited', ' credited ');

    // Combine words
    for (final word in combinedWords) {
      messageStr = messageStr.replaceAll(word.regex, word.word);
    }

    return messageStr.split(' ').where((str) => str.isNotEmpty).toList();
  }

  /// Gets processed message as a list of words
  static List<String> getProcessedMessage(dynamic message) {
    if (message is String) {
      return processMessage(message);
    } else if (message is List<String>) {
      return message;
    }
    return [];
  }

  /// Pads currency value to 2 decimal places
  static String padCurrencyValue(String val) {
    final parts = val.split('.');
    final lhs = parts[0];
    final rhs = parts.length > 1 ? parts[1] : '';
    return '$lhs.${rhs.padRight(2, '0')}';
  }

  /// Gets next words after a search word
  static String getNextWords(
    String source,
    String searchWord, [
    int count = 1,
  ]) {
    final splits = source.split(searchWord);
    if (splits.length < 2) return '';

    final nextGroup = splits[1];
    if (nextGroup.isNotEmpty) {
      final wordSplitRegex = RegExp(r'[^0-9a-zA-Z]+', caseSensitive: false);
      return nextGroup.trim().split(wordSplitRegex).take(count).join(' ');
    }
    return '';
  }
}
