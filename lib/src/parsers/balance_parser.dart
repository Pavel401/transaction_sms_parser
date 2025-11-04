import '../constants/keywords.dart';
import '../models/enums.dart';
import '../utils/message_processor.dart';

/// Parser for extracting balance information from SMS messages
class BalanceParser {
  /// Extracts balance from a position in the message
  static String _extractBalance(int index, String message, int length) {
    String balance = '';
    bool sawNumber = false;
    int invalidCharCount = 0;
    int start = index;

    while (start < length) {
      final char = message[start];

      if (char.codeUnitAt(0) >= '0'.codeUnitAt(0) &&
          char.codeUnitAt(0) <= '9'.codeUnitAt(0)) {
        sawNumber = true;
        balance += char;
      } else if (sawNumber) {
        if (char == '.') {
          if (invalidCharCount == 1) {
            break;
          }
          balance += char;
          invalidCharCount += 1;
        } else if (char != ',') {
          break;
        }
      }

      start += 1;
    }

    return balance;
  }

  /// Finds non-standard balance patterns
  static String? _findNonStandardBalance(
    String message,
    BalanceKeywordType keyWordType,
  ) {
    final balanceKeywords = keyWordType == BalanceKeywordType.available
        ? availableBalanceKeywords
        : outstandingBalanceKeywords;

    final balKeywordRegex = '(${balanceKeywords.join('|')})'.replaceAll(
      '/',
      r'\/',
    );
    final amountRegex = r'([\d]+\.[\d]+|[\d]+)';

    // balance 100.00
    RegExp regex = RegExp(
      '$balKeywordRegex\\s*$amountRegex',
      caseSensitive: false,
    );
    var matches = regex.allMatches(message);
    if (matches.isNotEmpty) {
      final balance = matches.first.group(0)?.split(' ').last;
      if (balance != null && MessageProcessor.isNumber(balance)) {
        return balance;
      }
    }

    // 100.00 available
    regex = RegExp('$amountRegex\\s*$balKeywordRegex', caseSensitive: false);
    matches = regex.allMatches(message);
    if (matches.isNotEmpty) {
      final balance = matches.first.group(0)?.split(' ').first;
      if (balance != null && MessageProcessor.isNumber(balance)) {
        return balance;
      }
    }

    return null;
  }

  /// Gets balance from the message
  static String? getBalance(
    dynamic message, [
    BalanceKeywordType keyWordType = BalanceKeywordType.available,
  ]) {
    final processedMessage = MessageProcessor.getProcessedMessage(message);
    final messageString = processedMessage.join(' ');
    int indexOfKeyword = -1;
    String balance = '';

    final balanceKeywords = keyWordType == BalanceKeywordType.available
        ? availableBalanceKeywords
        : outstandingBalanceKeywords;

    for (final word in balanceKeywords) {
      indexOfKeyword = messageString.indexOf(word);

      if (indexOfKeyword != -1) {
        indexOfKeyword += word.length;
        break;
      }
    }

    // Found the index of keyword, moving on to finding 'rs.' occurring after indexOfKeyword
    int index = indexOfKeyword;
    int indexOfRs = -1;

    // If keyword not found or not enough space for 'rs.', check non-standard
    if (indexOfKeyword == -1 || index + 3 > messageString.length) {
      balance = _findNonStandardBalance(messageString, keyWordType) ?? '';
      return balance.isNotEmpty
          ? MessageProcessor.padCurrencyValue(balance)
          : null;
    }

    String nextThreeChars = messageString.substring(index, index + 3);
    index += 3;

    while (index < messageString.length) {
      // Discard first char and add the current char at the end
      nextThreeChars = nextThreeChars.substring(1) + messageString[index];

      if (nextThreeChars == 'rs.') {
        indexOfRs = index + 2;
        break;
      }

      index += 1;
    }

    // No occurrence of 'rs.'
    if (indexOfRs == -1) {
      // Check for non-standard balance
      balance = _findNonStandardBalance(messageString, keyWordType) ?? '';
      return balance.isNotEmpty
          ? MessageProcessor.padCurrencyValue(balance)
          : null;
    }

    balance = _extractBalance(indexOfRs, messageString, messageString.length);

    return balance.isNotEmpty
        ? MessageProcessor.padCurrencyValue(balance)
        : null;
  }
}
