import '../models/enums.dart';

/// Available balance keywords
const List<String> availableBalanceKeywords = [
  'avbl bal',
  'available balance',
  'available limit',
  'available credit limit',
  'avbl. credit limit',
  'limit available',
  'a/c bal',
  'ac bal',
  'available bal',
  'avl bal',
  'updated balance',
  'total balance',
  'new balance',
  'bal',
  'avl lmt',
  'available',
];

/// Outstanding balance keywords
const List<String> outstandingBalanceKeywords = ['outstanding'];

/// Digital wallet names
const List<String> wallets = [
  'paytm',
  'simpl',
  'lazypay',
  'amazon_pay',
  'freecharge',
  'airtel_money',
  'oxigen',
  'ola_money',
  'jio_money',
  'itzcash',
  'payzapp',
  'yesbank_wallet',
  'mobikwik',
  'phonepe',
];

/// Map wallet names to WalletType enum
const Map<String, String> walletTypeMap = {
  'paytm': 'paytm',
  'simpl': 'simpl',
  'lazypay': 'lazyPay',
  'amazon_pay': 'amazonPay',
  'freecharge': 'freecharge',
  'airtel_money': 'airtelMoney',
  'oxigen': 'oxigen',
  'ola_money': 'olaMoney',
  'jio_money': 'jioMoney',
  'itzcash': 'itzCash',
  'payzapp': 'payZapp',
  'yesbank_wallet': 'yesBank',
  'mobikwik': 'mobikwik',
  'phonepe': 'phonePe',
};

/// UPI keywords
const List<String> upiKeywords = ['upi', 'ref no', 'upi ref', 'upi ref no'];

/// Card type keywords
const List<String> creditCardKeywords = ['credit', 'cc'];
const List<String> debitCardKeywords = ['debit', 'dc'];

/// Card scheme keywords
const Map<String, CardScheme> cardSchemeKeywords = {
  'visa': CardScheme.visa,
  'mastercard': CardScheme.mastercard,
  'master': CardScheme.mastercard,
  'mast': CardScheme.mastercard,
  'maestro': CardScheme.maestro,
  'maes': CardScheme.maestro,
  'rupay': CardScheme.rupay,
  'amex': CardScheme.amex,
  'american express': CardScheme.amex,
  'diners': CardScheme.diners,
  'dinr': CardScheme.diners,
  'sbi maestro': CardScheme.sbiMaestro,
  'smae': CardScheme.sbiMaestro,
};

/// Bank name keywords and codes
const Map<String, String> bankNameMap = {
  'sbi': 'State Bank of India',
  'hdfc': 'HDFC Bank',
  'icici': 'ICICI Bank',
  'axis': 'Axis Bank',
  'kotak': 'Kotak Mahindra Bank',
  'pnb': 'Punjab National Bank',
  'bob': 'Bank of Baroda',
  'boi': 'Bank of India',
  'idbi': 'IDBI Bank',
  'idfc': 'IDFC First Bank',
  'yes': 'Yes Bank',
  'rbl': 'RBL Bank',
  'indusind': 'IndusInd Bank',
  'federal': 'Federal Bank',
  'fede': 'Federal Bank',
  'citi': 'Citi Bank',
  'hsbc': 'HSBC Bank',
  'scb': 'Standard Chartered Bank',
  'dbs': 'DBS Bank',
  'corp': 'Corporation Bank',
  'andhra': 'Andhra Bank',
  'obc': 'Oriental Bank of Commerce',
  'aubl': 'AU Small Finance Bank',
  'dcb': 'DCB Bank',
  'synd': 'Syndicate Bank',
  'ubi': 'Union Bank of India',
  'cana': 'Canara Bank',
  'stcb': 'State Bank',
  'vijy': 'Vijaya Bank',
  'paytm': 'Paytm Payments Bank',
  'airtel': 'Airtel Payments Bank',
  'jio': 'Jio Payments Bank',
  'fino': 'Fino Payments Bank',
};

/// Combined word pattern
class CombinedWord {
  final RegExp regex;
  final String word;
  final AccountType type;

  const CombinedWord({
    required this.regex,
    required this.word,
    required this.type,
  });
}

/// Combined words for special cases
final List<CombinedWord> combinedWords = [
  CombinedWord(
    regex: RegExp(r'credit\s+card', caseSensitive: false),
    word: 'c_card',
    type: AccountType.card,
  ),
  CombinedWord(
    regex: RegExp(r'amazon\s+pay', caseSensitive: false),
    word: 'amazon_pay',
    type: AccountType.wallet,
  ),
  CombinedWord(
    regex: RegExp(r'uni\s+card', caseSensitive: false),
    word: 'uni_card',
    type: AccountType.card,
  ),
  CombinedWord(
    regex: RegExp(r'niyo\s+card', caseSensitive: false),
    word: 'niyo',
    type: AccountType.account,
  ),
  CombinedWord(
    regex: RegExp(r'slice\s+card', caseSensitive: false),
    word: 'slice_card',
    type: AccountType.card,
  ),
  CombinedWord(
    regex: RegExp(r'one\s*card', caseSensitive: false),
    word: 'one_card',
    type: AccountType.card,
  ),
  CombinedWord(
    regex: RegExp(r'airtel\s+money', caseSensitive: false),
    word: 'airtel_money',
    type: AccountType.wallet,
  ),
  CombinedWord(
    regex: RegExp(r'ola\s+money', caseSensitive: false),
    word: 'ola_money',
    type: AccountType.wallet,
  ),
  CombinedWord(
    regex: RegExp(r'jio\s+money', caseSensitive: false),
    word: 'jio_money',
    type: AccountType.wallet,
  ),
  CombinedWord(
    regex: RegExp(r'yes\s*bank\s+wallet', caseSensitive: false),
    word: 'yesbank_wallet',
    type: AccountType.wallet,
  ),
];

/// UPI handles
const List<String> upiHandles = [
  '@apl',
  '@yapl',
  '@upi',
  '@boi',
  '@cnrb',
  '@dlb',
  '@indus',
  '@pnb',
  '@sbi',
  '@dbs',
  '@fam',
  '@okhdfcbank',
  '@okaxis',
  '@okicici',
  '@yesg',
  '@icici',
  '@jupiteraxis',
  '@ikwik',
  '@jio',
  '@axb',
  '@paytm',
  '@pz',
  '@ybl',
  '@ibl',
  '@axl',
  '@sliceaxis',
  '@tapicici',
  '@zoicici',
  '@BARODAMPAY',
  '@rbl',
  '@idbi',
  '@aubank',
  '@axisbank',
  '@bandhan',
  '@kbl',
  '@federal',
  '@uco',
  '@citi',
  '@citigold',
  '@freecharge',
  '@oksbi',
  '@hsbc',
  '@indianbank',
  '@allbank',
  '@kotak',
  '@unionbankofindia',
  '@uboi',
  '@unionbank',
  '@sib',
  '@yespay',
];
