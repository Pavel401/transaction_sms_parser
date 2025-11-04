import '../constants/keywords.dart';
import '../utils/message_processor.dart';

/// Result of merchant parsing
class MerchantInfo {
  final String? merchant;
  final String? referenceNo;

  const MerchantInfo({this.merchant, this.referenceNo});
}

/// Parser for extracting merchant information from SMS messages
class MerchantParser {
  /// Extracts merchant information from the message
  static MerchantInfo extractMerchantInfo(dynamic message) {
    final processedMessage = MessageProcessor.getProcessedMessage(message);
    final messageString = processedMessage.join(' ');
    String? merchant;
    String? referenceNo;

    // Check for VPA
    if (processedMessage.contains('vpa')) {
      final idx = processedMessage.indexOf('vpa');
      // If keyword vpa is not the last one
      if (idx < processedMessage.length - 1) {
        final nextStr = processedMessage[idx + 1];
        // Extract name before @ symbol
        final parts = nextStr
            .replaceAll(RegExp(r'\(|\)', caseSensitive: false), ' ')
            .split(' ');
        if (parts.isNotEmpty) {
          final name = parts.first.split('@').first;
          merchant = name;
        }
      }
    }

    String match = '';
    for (final keyword in upiKeywords) {
      final idx = messageString.indexOf(keyword);
      if (idx > 0) {
        match = keyword;
        break;
      }
    }

    if (match.isNotEmpty) {
      final nextWord = MessageProcessor.getNextWords(messageString, match);
      if (MessageProcessor.isNumber(nextWord)) {
        referenceNo = nextWord;
      } else if (merchant != null) {
        final longestNumeric =
            nextWord
                .split(RegExp(r'[^0-9]', caseSensitive: false))
                .where((s) => s.isNotEmpty)
                .toList()
              ..sort((a, b) => b.length.compareTo(a.length));
        if (longestNumeric.isNotEmpty) {
          referenceNo = longestNumeric.first;
        }
      } else {
        merchant = nextWord;
      }

      if (merchant == null) {
        final upiRegex = RegExp(
          '[a-zA-Z0-9_-]+(${upiHandles.join('|')})',
          caseSensitive: false,
        );
        final matches = upiRegex.allMatches(messageString);
        if (matches.isNotEmpty) {
          merchant = matches.first.group(0)?.split(' ').last;
        }
      }
    }

    return MerchantInfo(merchant: merchant, referenceNo: referenceNo);
  }
}
