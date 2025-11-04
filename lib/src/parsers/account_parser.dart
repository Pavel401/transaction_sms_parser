import '../constants/keywords.dart';
import '../models/account_info.dart';
import '../models/enums.dart';
import '../utils/message_processor.dart';

/// Parser for extracting account information from SMS messages
class AccountParser {
  /// Extracts card information
  static AccountInfo _getCard(List<String> message, String originalMessage) {
    String combinedCardName = '';
    final cardIndex = message.indexWhere((word) {
      if (word == 'card') return true;

      // Check combined words of card type
      for (final w in combinedWords) {
        if (w.type == AccountType.card && w.word == word) {
          combinedCardName = w.word;
          return true;
        }
      }
      return false;
    });

    AccountInfo card = const AccountInfo(
      type: null,
      name: null,
      number: null,
      walletType: null,
      cardType: null,
      cardScheme: null,
      bankName: null,
    );

    if (cardIndex != -1) {
      // Detect card type (credit or debit)
      CardType? cardType;
      final lowerMessage = originalMessage.toLowerCase();

      for (final keyword in creditCardKeywords) {
        if (lowerMessage.contains(keyword)) {
          cardType = CardType.credit;
          break;
        }
      }

      if (cardType == null) {
        for (final keyword in debitCardKeywords) {
          if (lowerMessage.contains(keyword)) {
            cardType = CardType.debit;
            break;
          }
        }
      }

      // Detect card scheme (Visa, Mastercard, etc.)
      CardScheme? cardScheme;
      for (final entry in cardSchemeKeywords.entries) {
        if (lowerMessage.contains(entry.key)) {
          cardScheme = entry.value;
          break;
        }
      }

      // Detect bank name
      String? bankName;
      for (final entry in bankNameMap.entries) {
        if (lowerMessage.contains(entry.key)) {
          bankName = entry.value;
          break;
        }
      }

      if (cardIndex + 1 < message.length) {
        final cardNumber = message[cardIndex + 1];
        card = AccountInfo(
          type: AccountType.card,
          name: null,
          number: cardNumber,
          walletType: null,
          cardType: cardType,
          cardScheme: cardScheme,
          bankName: bankName,
        );

        // If the data is false positive, return with just the name
        if (!MessageProcessor.isNumber(cardNumber)) {
          return AccountInfo(
            type: combinedCardName.isNotEmpty ? AccountType.card : null,
            name: combinedCardName.isEmpty ? null : combinedCardName,
            number: null,
            walletType: null,
            cardType: cardType,
            cardScheme: cardScheme,
            bankName: bankName,
          );
        }
        return card;
      } else {
        // No card number found, but return card info if we have type or scheme
        if (cardType != null || cardScheme != null) {
          return AccountInfo(
            type: AccountType.card,
            name: combinedCardName.isEmpty ? null : combinedCardName,
            number: null,
            walletType: null,
            cardType: cardType,
            cardScheme: cardScheme,
            bankName: bankName,
          );
        }
      }
    }
    return const AccountInfo(
      type: null,
      name: null,
      number: null,
      walletType: null,
      cardType: null,
      cardScheme: null,
      bankName: null,
    );
  }

  /// Extracts UPI ID information
  static AccountInfo _getUpiAccount(dynamic message) {
    // Get original message to preserve case and special characters
    final String originalMessage = message is String
        ? message
        : message.join(' ');
    final lowerMessage = originalMessage.toLowerCase();

    // Look for UPI handles in the message
    for (final handle in upiHandles) {
      final handleLower = handle.toLowerCase();
      final handleIndex = lowerMessage.indexOf(handleLower);

      if (handleIndex != -1) {
        // Find the start of the UPI ID by looking backwards for word boundary
        int startIndex = handleIndex;

        // Move backwards to find the start of the UPI ID
        while (startIndex > 0) {
          final char = originalMessage[startIndex - 1];
          // Stop at whitespace, newline, or common delimiters
          if (char == ' ' ||
              char == '\n' ||
              char == '\r' ||
              char == ':' ||
              char == ',' ||
              char == ';' ||
              char == '(' ||
              char == ')' ||
              char == '[' ||
              char == ']' ||
              char == '{' ||
              char == '}') {
            break;
          }
          startIndex--;
        }

        // Extract the UPI ID (from start to end of handle)
        final endIndex = handleIndex + handle.length;
        final upiId = originalMessage.substring(startIndex, endIndex).trim();

        // Validate that the extracted UPI ID looks reasonable
        // UPI ID should contain @ and have some text before it
        if (upiId.contains('@') && upiId.indexOf('@') > 0) {
          return AccountInfo(
            type: AccountType.upi,
            name: upiId,
            number: null,
            walletType: null,
            cardType: null,
            cardScheme: null,
            bankName: null,
          );
        }
      }
    }

    return const AccountInfo(
      type: null,
      name: null,
      number: null,
      walletType: null,
      cardType: null,
      cardScheme: null,
      bankName: null,
    );
  }

  /// Extracts account information from processed message
  static AccountInfo getAccountInfo(dynamic message) {
    final processedMessage = MessageProcessor.getProcessedMessage(message);
    // Get original message for card detection
    final String originalMessage = message is String
        ? message
        : message.join(' ');
    int accountIndex = -1;
    AccountInfo account = const AccountInfo(
      type: null,
      name: null,
      number: null,
      walletType: null,
      cardType: null,
      cardScheme: null,
      bankName: null,
    );

    // First, check for UPI IDs
    final upiAccount = _getUpiAccount(message);
    if (upiAccount.type != null) {
      return upiAccount;
    }

    // Then, check for "card" keyword before checking for "ac"
    // This prevents false positives like "c_card" matching "ac"
    final hasCard = processedMessage.any(
      (word) =>
          word == 'card' ||
          combinedWords.any(
            (w) => w.type == AccountType.card && w.word == word,
          ),
    );

    if (hasCard) {
      account = _getCard(processedMessage, originalMessage);
      if (account.type != null) {
        // Extract last 4 digits if card number exists
        if (account.number != null && account.number!.length > 4) {
          account = AccountInfo(
            type: account.type,
            name: account.name,
            number: account.number!.substring(account.number!.length - 4),
            walletType: null,
            cardType: account.cardType,
            cardScheme: account.cardScheme,
            bankName: account.bankName,
          );
        }
        return account;
      }
    }

    // Now check for account number
    for (int index = 0; index < processedMessage.length; index++) {
      final word = processedMessage[index];

      if (word == 'ac') {
        if (index + 1 < processedMessage.length) {
          final accountNo = MessageProcessor.trimLeadingAndTrailingChars(
            processedMessage[index + 1],
          );

          if (!MessageProcessor.isNumber(accountNo)) {
            continue;
          } else {
            accountIndex = index;

            // Detect bank name for account
            String? bankName;
            final lowerMessage = originalMessage.toLowerCase();
            for (final entry in bankNameMap.entries) {
              if (lowerMessage.contains(entry.key)) {
                bankName = entry.value;
                break;
              }
            }

            account = AccountInfo(
              type: AccountType.account,
              name: null,
              number: accountNo,
              walletType: null,
              cardType: null,
              cardScheme: null,
              bankName: bankName,
            );
            break;
          }
        } else {
          continue;
        }
      } else if (word.contains('ac')) {
        final extractedAccountNo = MessageProcessor.extractBondedAccountNo(
          word,
        );

        if (extractedAccountNo.isEmpty) {
          continue;
        } else {
          accountIndex = index;

          // Detect bank name for account
          String? bankName;
          final lowerMessage = originalMessage.toLowerCase();
          for (final entry in bankNameMap.entries) {
            if (lowerMessage.contains(entry.key)) {
              bankName = entry.value;
              break;
            }
          }

          account = AccountInfo(
            type: AccountType.account,
            name: null,
            number: extractedAccountNo,
            walletType: null,
            cardType: null,
            cardScheme: null,
            bankName: bankName,
          );
          break;
        }
      }
    }

    // No occurrence of the word "ac". (Card check was done earlier)
    // Check for wallets
    if (accountIndex == -1 && account.type == null) {
      final wallet = processedMessage.firstWhere(
        (word) => wallets.contains(word),
        orElse: () => '',
      );
      if (wallet.isNotEmpty) {
        // Get the corresponding WalletType
        WalletType? walletType;
        if (walletTypeMap.containsKey(wallet)) {
          final walletTypeName = walletTypeMap[wallet]!;
          walletType = WalletType.values.firstWhere(
            (e) => e.name == walletTypeName,
            orElse: () => WalletType.paytm,
          );
        }

        account = AccountInfo(
          type: AccountType.wallet,
          name: wallet,
          number: null,
          walletType: walletType,
          cardType: null,
          cardScheme: null,
          bankName: null,
        );
      }
    }

    // Check for special accounts
    if (account.type == null) {
      final specialAccount = combinedWords
          .where((word) => word.type == AccountType.account)
          .firstWhere(
            (w) => processedMessage.contains(w.word),
            orElse: () => CombinedWord(
              regex: RegExp(''),
              word: '',
              type: AccountType.account,
            ),
          );
      if (specialAccount.word.isNotEmpty) {
        // Detect bank name for special account
        String? bankName;
        final lowerMessage = originalMessage.toLowerCase();
        for (final entry in bankNameMap.entries) {
          if (lowerMessage.contains(entry.key)) {
            bankName = entry.value;
            break;
          }
        }

        account = AccountInfo(
          type: specialAccount.type,
          name: specialAccount.word,
          number: null,
          walletType: null,
          cardType: null,
          cardScheme: null,
          bankName: bankName,
        );
      }
    }

    // Extract last 4 digits of account number
    if (account.number != null && account.number!.length > 4) {
      account = AccountInfo(
        type: account.type,
        name: account.name,
        number: account.number!.substring(account.number!.length - 4),
        walletType: account.walletType,
        cardType: account.cardType,
        cardScheme: account.cardScheme,
        bankName: account.bankName,
      );
    }

    return account;
  }
}
