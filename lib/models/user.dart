class User {
  final int id;
  final String name;
  final String phone;
  final String email;
  final double walletBalance;
  final String accountNumber;
  final String bankName;
  final bool hasTransactionPin;
  final bool biometricsEnabled;

  User({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.walletBalance,
    required this.accountNumber,
    required this.bankName,
    required this.hasTransactionPin,
    required this.biometricsEnabled,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: int.parse(json['id'].toString()),
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
      walletBalance: double.parse(json['wallet_balance'].toString()),
      accountNumber: json['account_number'] ?? '',
      bankName: json['bank_name'] ?? '',
      hasTransactionPin: json['has_transaction_pin'] == true,
      biometricsEnabled: json['biometrics_enabled'] == true,
    );
  }
}
