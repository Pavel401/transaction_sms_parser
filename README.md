# 💳 Transaction SMS Parser

[![Pub Version](https://img.shields.io/pub/v/transaction_sms_parser)](https://pub.dev/packages/transaction_sms_parser)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](https://opensource.org/licenses/MIT)
[![Dart](https://img.shields.io/badge/Dart-3.9.2+-blue.svg)](https://dart.dev)
[![Flutter](https://img.shields.io/badge/Flutter-1.17.0+-blue.svg)](https://flutter.dev)

A powerful and intelligent Dart/Flutter package for parsing transaction SMS messages from banks, payment apps, and digital wallets. Extract comprehensive transaction details including amounts, account types, card information, wallet providers, merchant details, and balance information with high accuracy.

## ✨ Features

- 🏦 **Multi-Source Support**: Parse SMS from 30+ Indian banks and financial institutions
- 💳 **Card Detection**: Identify credit/debit cards with scheme detection (Visa, Mastercard, RuPay, Amex, Maestro, Diners)
- 📱 **Digital Wallets**: Support for 14 popular wallets (PayTM, PhonePe, Amazon Pay, MobiKwik, etc.)
- 🔄 **UPI Transactions**: Extract UPI IDs, merchant info, and reference numbers (95+ UPI handles supported)
- 💰 **Smart Parsing**: Intelligent extraction of amounts, transaction types (debit/credit), and balances
- 🏪 **Merchant Detection**: Identify merchant names and payment details
- 📊 **Balance Information**: Available balance and outstanding balance (for credit cards)
- 🎯 **Type-Safe**: Full TypeScript-like type safety with Dart enums and models
- 🧪 **Well-Tested**: Comprehensive test coverage
- 🚀 **High Performance**: Optimized pattern matching and processing

## 🎯 Supported Features

### Account Types
- **Bank Accounts** (AC, Account, A/C)
- **Credit Cards** (Visa, Mastercard, RuPay, Amex, Diners)
- **Debit Cards** (Visa, Mastercard, Maestro, RuPay, SBI Maestro)
- **Digital Wallets** (14 providers)
- **UPI Transactions** (95+ UPI handles)

### Card Schemes
| Scheme | Supported |
|--------|-----------|
| Visa | ✅ |
| Mastercard | ✅ |
| Maestro | ✅ |
| RuPay | ✅ |
| American Express | ✅ |
| Diners Club | ✅ |
| SBI Maestro | ✅ |

### Supported Wallets
| Wallet | Code |
|--------|------|
| PayTM | `paytm` |
| PhonePe | `phonePe` |
| Amazon Pay | `amazonPay` |
| MobiKwik | `mobikwik` |
| Freecharge | `freecharge` |
| Airtel Money | `airtelMoney` |
| Ola Money | `olaMoney` |
| Jio Money | `jioMoney` |
| HDFC PayZapp | `payZapp` |
| Yes Bank Wallet | `yesBank` |
| ItzCash | `itzCash` |
| Oxigen | `oxigen` |
| Simpl | `simpl` |
| LazyPay | `lazyPay` |

### Supported Banks (30+)
SBI, HDFC, ICICI, Axis, Kotak, PNB, Bank of Baroda, Bank of India, IDBI, IDFC First, Yes Bank, RBL, IndusInd, Federal Bank, Citi, HSBC, Standard Chartered, DBS, Union Bank, Canara Bank, and more...

## 📦 Installation

Add this to your package's `pubspec.yaml` file:

```yaml
dependencies:
  transaction_sms_parser: ^0.0.1
```

Then run:

```bash
dart pub get
# or for Flutter projects
flutter pub get
```

## 🚀 Quick Start

```dart
import 'package:transaction_sms_parser/transaction_sms_parser.dart';

void main() {
  const smsMessage = 'Rs.500.00 debited from card 1234 on 01-Jan-23. Avbl bal Rs.10000.00';
  
  final transactionInfo = TransactionEngine.getTransactionInfo(smsMessage);
  
  print('Account Type: ${transactionInfo.account.type}');
  print('Card Number: ${transactionInfo.account.number}');
  print('Transaction Type: ${transactionInfo.transaction.type}');
  print('Amount: ${transactionInfo.transaction.amount}');
  print('Balance: ${transactionInfo.balance?.available}');
}
```

## 📖 Usage Examples

### 1. Bank Account Transaction

```dart
const message = 'Rs.1000.00 credited to AC 5678 on 01-Jan-23. Available balance Rs.20000.00';
final result = TransactionEngine.getTransactionInfo(message);

// Output:
// account.type: AccountType.account
// account.number: "5678"
// account.bankName: "HDFC Bank" (if detected)
// transaction.type: TransactionType.credit
// transaction.amount: "1000.00"
// balance.available: "20000.00"
```

### 2. Credit Card Transaction with Full Details

```dart
const message = 'Rs.2000 spent on HDFC Visa Credit Card 4321. Avbl credit limit Rs.50000. Outstanding Rs.10000';
final result = TransactionEngine.getTransactionInfo(message);

// Output:
// account.type: AccountType.card
// account.cardType: CardType.credit
// account.cardScheme: CardScheme.visa
// account.bankName: "HDFC Bank"
// account.number: "4321"
// transaction.type: TransactionType.debit
// transaction.amount: "2000.00"
// balance.available: "50000.00"
// balance.outstanding: "10000.00"
```

### 3. Digital Wallet Transaction

```dart
const message = 'Rs.250 debited from Paytm wallet. Available bal Rs.750';
final result = TransactionEngine.getTransactionInfo(message);

// Output:
// account.type: AccountType.wallet
// account.walletType: WalletType.paytm
// account.name: "paytm"
// transaction.type: TransactionType.debit
// transaction.amount: "250.00"
// balance.available: "750.00"
```

### 4. UPI Transaction

```dart
const message = 'Rs.500 sent to merchant@ybl via UPI. UPI Ref No 123456789. Avbl bal Rs.5000';
final result = TransactionEngine.getTransactionInfo(message);

// Output:
// account.type: AccountType.upi
// account.name: "merchant@ybl"
// transaction.type: TransactionType.debit
// transaction.amount: "500.00"
// transaction.merchant: "merchant"
// transaction.referenceNo: "123456789"
// balance.available: "5000.00"
```

### 5. PhonePe Transaction

```dart
const message = 'Rs 150.00 debited from account ending 1234 to 9876543210@ybl on 04-11-25. UPI Ref: 432198765';
final result = TransactionEngine.getTransactionInfo(message);

// Output:
// account.type: AccountType.upi
// account.name: "9876543210@ybl"
// transaction.amount: "150.00"
// transaction.referenceNo: "432198765"
```

## 🔧 API Reference

### Main Class: `TransactionEngine`

#### `getTransactionInfo(String message)`
Parses a complete transaction SMS and returns a `TransactionInfo` object.

```dart
static TransactionInfo getTransactionInfo(String message)
```

### Models

#### `TransactionInfo`
```dart
class TransactionInfo {
  final AccountInfo account;
  final Balance? balance;
  final Transaction transaction;
}
```

#### `AccountInfo`
```dart
class AccountInfo {
  final AccountType? type;           // card, wallet, account, upi
  final String? number;              // Last 4 digits
  final String? name;                // Wallet/account name
  final WalletType? walletType;      // Specific wallet provider
  final CardType? cardType;          // credit or debit
  final CardScheme? cardScheme;      // visa, mastercard, etc.
  final String? bankName;            // Bank name
}
```

#### `Transaction`
```dart
class Transaction {
  final TransactionType? type;       // debit or credit
  final String? amount;              // Transaction amount
  final String? merchant;            // Merchant name or UPI ID
  final String? referenceNo;         // Transaction reference
}
```

#### `Balance`
```dart
class Balance {
  final String? available;           // Available balance
  final String? outstanding;         // Outstanding amount (cards)
}
```

### Individual Parsers

You can also use individual parsers for specific information:

```dart
// Transaction amount only
final amount = TransactionParser.getTransactionAmount('Rs.500 debited');
print(amount); // "500.00"

// Transaction type only
final type = TransactionParser.getTransactionType('Amount credited');
print(type); // TransactionType.credit

// Account info only
final account = AccountParser.getAccountInfo('Payment from AC 1234');
print(account.type); // AccountType.account
print(account.number); // "1234"

// Balance only
final balance = BalanceParser.getBalance('Available balance Rs.10000', BalanceKeywordType.available);
print(balance); // "10000.00"

// Merchant info only
final merchant = MerchantParser.extractMerchantInfo('Paid to merchant@upi');
print(merchant.merchant); // "merchant"
```

## 🧪 Testing

The package includes comprehensive tests. Run them with:

```bash
dart test
# or for Flutter projects
flutter test
```

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request. For major changes, please open an issue first to discuss what you would like to change.

### Development Setup

1. Clone the repository
2. Run `dart pub get` or `flutter pub get`
3. Make your changes
4. Add tests for new features
5. Run tests with `dart test` or `flutter test`
6. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- Inspired by the need to parse financial SMS messages in Indian banking ecosystem
- Built with ❤️ using Dart and Flutter
- Special thanks to all contributors

## 📞 Support

If you like this package, please give it a ⭐ on [GitHub](https://github.com/yourusername/transaction_sms_parser)!

For issues and feature requests, please file them in the [issue tracker](https://github.com/yourusername/transaction_sms_parser/issues).

## 🔄 Changelog

See [CHANGELOG.md](CHANGELOG.md) for a list of changes in each version.

## 📚 Additional Resources

- [API Documentation](https://pub.dev/documentation/transaction_sms_parser/latest/)
- [Example App](example/)
- [Report Issues](https://github.com/yourusername/transaction_sms_parser/issues)

---

Made with ❤️ for the Flutter community
