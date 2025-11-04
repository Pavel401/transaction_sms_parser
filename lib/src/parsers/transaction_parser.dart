import '../models/enums.dart';
import '../utils/message_processor.dart';

/// Parser for transaction-specific information
class TransactionParser {
  /// Gets transaction amount from the message
  static String getTransactionAmount(dynamic message) {
    final processedMessage = MessageProcessor.getProcessedMessage(message);
    final index = processedMessage.indexOf('rs.');

    // If "rs." does not exist, return empty string
    if (index == -1) {
      return '';
    }

    if (index + 1 >= processedMessage.length) {
      return '';
    }

    String money = processedMessage[index + 1];
    money = money.replaceAll(',', '');

    // If data is false positive, look ahead one index
    if (!MessageProcessor.isNumber(money)) {
      if (index + 2 >= processedMessage.length) {
        return '';
      }
      money = processedMessage[index + 2];
      money = money.replaceAll(',', '');

      // If this is also false positive, return empty string
      if (!MessageProcessor.isNumber(money)) {
        return '';
      }
      return MessageProcessor.padCurrencyValue(money);
    }
    return MessageProcessor.padCurrencyValue(money);
  }

  /// Gets transaction type (debit or credit) from the message
  static TransactionType? getTransactionType(dynamic message) {
    final creditPattern = RegExp(
      r'(?:credited|credit|deposited|added|received|refund|repayment)',
      caseSensitive: false,
    );
    final debitPattern = RegExp(
      r'(?:debited|debit|deducted)',
      caseSensitive: false,
    );
    final miscPattern = RegExp(
      r'(?:payment|spent|paid|used\s+at|charged|transaction\son|transaction\sfee|tran|booked|purchased|sent\s+to|purchase\s+of|spent\s+on)',
      caseSensitive: false,
    );

    final messageStr = message is List<String>
        ? message.join(' ')
        : message.toString();

    if (debitPattern.hasMatch(messageStr)) {
      return TransactionType.debit;
    }
    if (miscPattern.hasMatch(messageStr)) {
      return TransactionType.debit;
    }
    if (creditPattern.hasMatch(messageStr)) {
      return TransactionType.credit;
    }

    return null;
  }
}
