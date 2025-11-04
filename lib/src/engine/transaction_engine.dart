import '../models/account_info.dart';
import '../models/balance.dart';
import '../models/enums.dart';
import '../models/transaction.dart';
import '../models/transaction_info.dart';
import '../parsers/account_parser.dart';
import '../parsers/balance_parser.dart';
import '../parsers/merchant_parser.dart';
import '../parsers/transaction_parser.dart';
import '../utils/message_processor.dart';

/// Engine for extracting complete transaction information from SMS
class TransactionEngine {
  /// Gets complete transaction information from an SMS message
  static TransactionInfo getTransactionInfo(String message) {
    if (message.isEmpty) {
      return TransactionInfo(
        account: const AccountInfo(
          type: null,
          number: null,
          name: null,
          walletType: null,
          cardType: null,
          cardScheme: null,
          bankName: null,
        ),
        balance: null,
        transaction: const Transaction(
          type: null,
          amount: null,
          merchant: null,
          referenceNo: null,
        ),
      );
    }

    final processedMessage = MessageProcessor.processMessage(message);
    final account = AccountParser.getAccountInfo(processedMessage);
    final availableBalance = BalanceParser.getBalance(
      processedMessage,
      BalanceKeywordType.available,
    );
    final transactionAmount = TransactionParser.getTransactionAmount(
      processedMessage,
    );

    final isValid =
        [
          availableBalance ?? '',
          transactionAmount,
          account.number ?? '',
        ].where((x) => x.isNotEmpty).length >=
        2;

    final transactionType = isValid
        ? TransactionParser.getTransactionType(processedMessage)
        : null;

    Balance balance = Balance(available: availableBalance, outstanding: null);

    if (account.type == AccountType.card) {
      final outstanding = BalanceParser.getBalance(
        processedMessage,
        BalanceKeywordType.outstanding,
      );
      balance = Balance(available: availableBalance, outstanding: outstanding);
    }

    final merchantInfo = MerchantParser.extractMerchantInfo(message);

    return TransactionInfo(
      account: account,
      balance: balance,
      transaction: Transaction(
        type: transactionType,
        amount: transactionAmount.isEmpty ? null : transactionAmount,
        merchant: merchantInfo.merchant,
        referenceNo: merchantInfo.referenceNo,
      ),
    );
  }
}
