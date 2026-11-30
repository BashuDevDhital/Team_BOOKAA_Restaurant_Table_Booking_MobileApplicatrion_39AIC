import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../Widgets/app_theme.dart';

// =============================================================================
// MODELS
// =============================================================================

class DigitalWallet {
  final String id;
  final String name;
  final Color logoBgColor;
  final String logoText;
  bool isLinked;
  String? phoneNumber;

  DigitalWallet({
    required this.id,
    required this.name,
    required this.logoBgColor,
    required this.logoText,
    required this.isLinked,
    this.phoneNumber,
  });
}

class SavedCardItem {
  final String id;
  final String brand; // 'Visa' or 'Mastercard'
  final String maskedNumber;
  final String expiry;
  final String holderName;
  bool isDefault;

  SavedCardItem({
    required this.id,
    required this.brand,
    required this.maskedNumber,
    required this.expiry,
    required this.holderName,
    this.isDefault = false,
  });
}

class PaymentTransaction {
  final String id;
  final String restaurantName;
  final String date;
  final String amount;
  final String status; // 'Paid' or 'Refunded'

  PaymentTransaction({
    required this.id,
    required this.restaurantName,
    required this.date,
    required this.amount,
    required this.status,
  });
}

// =============================================================================
// PAYMENT METHODS PAGE
// =============================================================================

class PaymentMethodsPage extends StatefulWidget {
  const PaymentMethodsPage({super.key});

  @override
  State<PaymentMethodsPage> createState() => _PaymentMethodsPageState();
}

class _PaymentMethodsPageState extends State<PaymentMethodsPage> {
  // Sample Wallets
  late List<DigitalWallet> _wallets;

  // Sample Saved Cards
  late List<SavedCardItem> _cards;

  // Default Payment Selection
  String _selectedPaymentMethod = 'Pay at restaurant';

  // Sample Transactions
  late List<PaymentTransaction> _transactions;

  @override
  void initState() {
    super.initState();
    _initSampleData();
  }

  void _initSampleData() {
    _wallets = [
      DigitalWallet(
        id: '1',
        name: 'eSewa',
        logoBgColor: const Color(0xFF60BB46),
        logoText: 'e',
        isLinked: true,
        phoneNumber: '98XXXXXX21',
      ),
      DigitalWallet(
        id: '2',
        name: 'Khalti',
        logoBgColor: const Color(0xFF5C2D91),
        logoText: 'K',
        isLinked: false,
      ),
      DigitalWallet(
        id: '3',
        name: 'IME Pay',
        logoBgColor: const Color(0xFFED1C24),
        logoText: 'IME',
        isLinked: false,
      ),
    ];

    _cards = [
      SavedCardItem(
        id: 'c1',
        brand: 'Visa',
        maskedNumber: '•••• •••• •••• 4242',
        expiry: '12/28',
        holderName: 'AAYUSH SHRESTHA',
        isDefault: true,
      ),
      SavedCardItem(
        id: 'c2',
        brand: 'Mastercard',
        maskedNumber: '•••• •••• •••• 8888',
        expiry: '09/27',
        holderName: 'AAYUSH SHRESTHA',
        isDefault: false,
      ),
    ];

    _transactions = [
      PaymentTransaction(
        id: 't1',
        restaurantName: 'Bao Basera',
        date: 'Nov 28, 2026',
        amount: 'Rs. 1,200',
        status: 'Paid',
      ),
      PaymentTransaction(
        id: 't2',
        restaurantName: 'Roadhouse Cafe',
        date: 'Nov 20, 2026',
        amount: 'Rs. 1,500',
        status: 'Paid',
      ),
      PaymentTransaction(
        id: 't3',
        restaurantName: 'Fire and Ice Pizzeria',
        date: 'Oct 18, 2026',
        amount: 'Rs. 800',
        status: 'Refunded',
      ),
    ];
  }

  void _showSnackBar(String message, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: AppTheme.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.white,
          ),
        ),
        backgroundColor: AppColors.textCharcoal,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        duration: const Duration(seconds: 3),
        action: action,
      ),
    );
  }

  // Wallet Actions
  void _openLinkWalletSheet(DigitalWallet wallet) {
    final phoneController = TextEditingController();
    String? errorText;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              padding: EdgeInsets.only(
                top: 24,
                left: 24,
                right: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              decoration: const BoxDecoration(
                color: AppColors.bgCream,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.inputBorder,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: wallet.logoBgColor,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          wallet.logoText,
                          style: AppTheme.inter(
                            fontSize: wallet.logoText.length > 2 ? 10 : 14,
                            fontWeight: FontWeight.w800,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Link ${wallet.name}',
                        style: AppTheme.dmSans(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textCharcoal,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Enter your registered 10-digit mobile number.',
                    style: AppTheme.inter(fontSize: 13, color: AppColors.mutedGray),
                  ),
                  const SizedBox(height: 20),
                  AppTextField(
                    label: 'Mobile Number',
                    hint: '98XXXXXXXX',
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    errorText: errorText,
                  ),
                  const SizedBox(height: 24),
                  PrimaryButton(
                    label: 'Link Wallet',
                    onPressed: () {
                      final text = phoneController.text.trim();
                      if (text.length != 10 ||
                          !(text.startsWith('98') || text.startsWith('97')) ||
                          int.tryParse(text) == null) {
                        setSheetState(() {
                          errorText = 'Enter valid 10-digit number starting with 98 or 97';
                        });
                        return;
                      }

                      final masked = '${text.substring(0, 2)}XXXXXX${text.substring(8)}';
                      setState(() {
                        wallet.isLinked = true;
                        wallet.phoneNumber = masked;
                      });
                      Navigator.pop(ctx);
                      _showSnackBar('${wallet.name} linked successfully');
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _confirmUnlinkWallet(DigitalWallet wallet) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgCream,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          'Unlink ${wallet.name}',
          style: AppTheme.dmSans(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textCharcoal,
          ),
        ),
        content: Text(
          'Are you sure you want to unlink your ${wallet.name} account (${wallet.phoneNumber ?? ''})?',
          style: AppTheme.inter(fontSize: 14, color: AppColors.textCharcoal),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: AppTheme.inter(fontWeight: FontWeight.w600, color: AppColors.mutedGray),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() {
                wallet.isLinked = false;
                wallet.phoneNumber = null;
                if (_selectedPaymentMethod == wallet.name) {
                  _selectedPaymentMethod = 'Pay at restaurant';
                }
              });
              _showSnackBar('${wallet.name} unlinked');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD32F2F),
              foregroundColor: AppColors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            child: Text(
              'Unlink',
              style: AppTheme.inter(fontWeight: FontWeight.w700, color: AppColors.white),
            ),
          ),
        ],
      ),
    );
  }

  // Card Actions
  void _openAddCardSheet() {
    final cardNumberController = TextEditingController();
    final cardHolderController = TextEditingController();
    final expiryController = TextEditingController();
    final cvvController = TextEditingController();

    String? numberError;
    String? nameError;
    String? expiryError;
    String? cvvError;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              padding: EdgeInsets.only(
                top: 24,
                left: 24,
                right: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              decoration: const BoxDecoration(
                color: AppColors.bgCream,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.inputBorder,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Add New Card',
                      style: AppTheme.dmSans(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textCharcoal,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Boo-KAA encrypts all details. Full card numbers are never stored.',
                      style: AppTheme.inter(fontSize: 13, color: AppColors.mutedGray),
                    ),
                    const SizedBox(height: 20),

                    // Card Number
                    AppTextField(
                      label: 'Card Number',
                      hint: '4111 2222 3333 4444',
                      controller: cardNumberController,
                      keyboardType: TextInputType.number,
                      errorText: numberError,
                      onChanged: (val) {
                        final digits = val.replaceAll(RegExp(r'\D'), '');
                        if (digits.length > 16) return;
                        final buffer = StringBuffer();
                        for (int i = 0; i < digits.length; i++) {
                          if (i > 0 && i % 4 == 0) buffer.write(' ');
                          buffer.write(digits[i]);
                        }
                        final formatted = buffer.toString();
                        if (formatted != val) {
                          cardNumberController.value = TextEditingValue(
                            text: formatted,
                            selection: TextSelection.collapsed(offset: formatted.length),
                          );
                        }
                      },
                    ),
                    const SizedBox(height: 16),

                    // Cardholder Name
                    AppTextField(
                      label: 'Cardholder Name',
                      hint: 'AAYUSH SHRESTHA',
                      controller: cardHolderController,
                      errorText: nameError,
                    ),
                    const SizedBox(height: 16),

                    // Expiry and CVV Row
                    Row(
                      children: [
                        Expanded(
                          child: AppTextField(
                            label: 'Expiry Date',
                            hint: 'MM/YY',
                            controller: expiryController,
                            keyboardType: TextInputType.number,
                            errorText: expiryError,
                            onChanged: (val) {
                              final digits = val.replaceAll(RegExp(r'\D'), '');
                              if (digits.length > 4) return;
                              var formatted = digits;
                              if (digits.length >= 3) {
                                formatted = '${digits.substring(0, 2)}/${digits.substring(2)}';
                              }
                              if (formatted != val) {
                                expiryController.value = TextEditingValue(
                                  text: formatted,
                                  selection: TextSelection.collapsed(offset: formatted.length),
                                );
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: AppTextField(
                            label: 'CVV',
                            hint: '123',
                            obscureText: true,
                            controller: cvvController,
                            keyboardType: TextInputType.number,
                            errorText: cvvError,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    PrimaryButton(
                      label: 'Save Card',
                      onPressed: () {
                        setSheetState(() {
                          numberError = null;
                          nameError = null;
                          expiryError = null;
                          cvvError = null;
                        });

                        final numDigits = cardNumberController.text.replaceAll(RegExp(r'\D'), '');
                        final name = cardHolderController.text.trim();
                        final expiry = expiryController.text.trim();
                        final cvv = cvvController.text.trim();

                        bool valid = true;
                        if (numDigits.length != 16) {
                          setSheetState(() => numberError = 'Enter valid 16-digit card number');
                          valid = false;
                        }
                        if (name.isEmpty) {
                          setSheetState(() => nameError = 'Cardholder name is required');
                          valid = false;
                        }
                        if (expiry.length != 5 || !expiry.contains('/')) {
                          setSheetState(() => expiryError = 'Format MM/YY required');
                          valid = false;
                        } else {
                          final parts = expiry.split('/');
                          final mm = int.tryParse(parts[0]) ?? 0;
                          final yy = int.tryParse(parts[1]) ?? 0;
                          if (mm < 1 || mm > 12 || yy < 26) {
                            setSheetState(() => expiryError = 'Invalid or expired date');
                            valid = false;
                          }
                        }
                        if (cvv.length != 3 || int.tryParse(cvv) == null) {
                          setSheetState(() => cvvError = '3 digits');
                          valid = false;
                        }

                        if (!valid) return;

                        final brand = numDigits.startsWith('4')
                            ? 'Visa'
                            : numDigits.startsWith('5')
                                ? 'Mastercard'
                                : 'Card';

                        final last4 = numDigits.substring(12);
                        final newCard = SavedCardItem(
                          id: DateTime.now().millisecondsSinceEpoch.toString(),
                          brand: brand,
                          maskedNumber: '•••• •••• •••• $last4',
                          expiry: expiry,
                          holderName: name.toUpperCase(),
                          isDefault: _cards.isEmpty,
                        );

                        setState(() {
                          _cards.add(newCard);
                        });

                        // Clear sensitive data from memory
                        cardNumberController.clear();
                        cardHolderController.clear();
                        expiryController.clear();
                        cvvController.clear();

                        Navigator.pop(ctx);
                        _showSnackBar('Card added successfully');
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _setCardAsDefault(SavedCardItem card) {
    setState(() {
      for (final c in _cards) {
        c.isDefault = (c.id == card.id);
      }
    });
    _showSnackBar('${card.brand} ending ${card.maskedNumber.split(' ').last} set as default');
  }

  void _removeCard(SavedCardItem card) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgCream,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          'Remove Card',
          style: AppTheme.dmSans(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textCharcoal,
          ),
        ),
        content: Text(
          'Remove ${card.brand} ending in ${card.maskedNumber.split(' ').last}?',
          style: AppTheme.inter(fontSize: 14, color: AppColors.textCharcoal),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: AppTheme.inter(fontWeight: FontWeight.w600, color: AppColors.mutedGray),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              final removedIndex = _cards.indexOf(card);
              setState(() {
                _cards.remove(card);
                if (card.isDefault && _cards.isNotEmpty) {
                  _cards.first.isDefault = true;
                }
              });

              _showSnackBar(
                'Card removed',
                action: SnackBarAction(
                  label: 'Undo',
                  textColor: AppColors.primaryOrange,
                  onPressed: () {
                    setState(() {
                      _cards.insert(removedIndex, card);
                    });
                  },
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD32F2F),
              foregroundColor: AppColors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            child: Text(
              'Remove',
              style: AppTheme.inter(fontWeight: FontWeight.w700, color: AppColors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgCream,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Back Button & Title Header
              Row(
                children: [
                  Semantics(
                    button: true,
                    label: 'Back to profile',
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.inputBorder),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textCharcoal, size: 20),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'YOUR WALLET',
                          style: AppTheme.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.burntOrange,
                            letterSpacing: 1.2,
                          ),
                        ),
                        Text(
                          'Payment methods',
                          style: AppTheme.dmSans(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textCharcoal,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              Text(
                'Used for pre-order payments and booking deposits.',
                style: AppTheme.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: AppColors.mutedGray,
                ),
              ),
              const SizedBox(height: 24),

              // 1. Digital Wallets Section
              _buildSectionHeader('Digital Wallets'),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.inputBorder),
                ),
                child: Column(
                  children: _wallets.asMap().entries.map((entry) {
                    final index = entry.key;
                    final wallet = entry.value;
                    final showDivider = index < _wallets.length - 1;

                    return Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          child: Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: wallet.logoBgColor,
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  wallet.logoText,
                                  style: AppTheme.inter(
                                    fontSize: wallet.logoText.length > 2 ? 11 : 16,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      wallet.name,
                                      style: AppTheme.inter(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textCharcoal,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      wallet.isLinked
                                          ? 'Linked (${wallet.phoneNumber})'
                                          : 'Not linked',
                                      style: AppTheme.inter(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: wallet.isLinked
                                            ? AppColors.availabilityGreen
                                            : AppColors.mutedGray,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              OutlinedButton(
                                onPressed: () {
                                  HapticFeedback.selectionClick();
                                  if (wallet.isLinked) {
                                    _confirmUnlinkWallet(wallet);
                                  } else {
                                    _openLinkWalletSheet(wallet);
                                  }
                                },
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: wallet.isLinked ? AppColors.bgCream : AppColors.softCreamCard,
                                  side: BorderSide(
                                    color: wallet.isLinked ? AppColors.inputBorder : AppColors.primaryOrange,
                                  ),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                  minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text(
                                  wallet.isLinked ? 'Unlink' : 'Link',
                                  style: AppTheme.inter(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: wallet.isLinked ? AppColors.textCharcoal : AppColors.burntOrange,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (showDivider)
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16),
                            child: Divider(height: 1, color: AppColors.inputBorder),
                          ),
                      ],
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 28),

              // 2. Saved Cards Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildSectionHeader('Saved Cards'),
                  TextButton.icon(
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      _openAddCardSheet();
                    },
                    icon: const Icon(Icons.add_circle_outline_rounded, size: 18, color: AppColors.burntOrange),
                    label: Text(
                      'Add Card',
                      style: AppTheme.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.burntOrange,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              if (_cards.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.inputBorder),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.credit_card_off_rounded, size: 36, color: AppColors.mutedGray),
                      const SizedBox(height: 8),
                      Text(
                        'No cards added yet',
                        style: AppTheme.inter(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.mutedGray),
                      ),
                    ],
                  ),
                )
              else
                Column(
                  children: _cards.map((card) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: card.isDefault
                              ? [const Color(0xFF2A2826), const Color(0xFF4A443F)]
                              : [const Color(0xFF3A342D), const Color(0xFF211F1D)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    card.brand == 'Visa'
                                        ? Icons.credit_card_rounded
                                        : Icons.payment_rounded,
                                    color: AppColors.primaryOrange,
                                    size: 24,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    card.brand,
                                    style: AppTheme.dmSans(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.white,
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  if (card.isDefault)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryOrange,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        'Default',
                                        style: AppTheme.inter(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.textCharcoal,
                                        ),
                                      ),
                                    ),
                                  PopupMenuButton<String>(
                                    icon: const Icon(Icons.more_vert_rounded, color: AppColors.white, size: 20),
                                    onSelected: (val) {
                                      if (val == 'default') {
                                        _setCardAsDefault(card);
                                      } else if (val == 'remove') {
                                        _removeCard(card);
                                      }
                                    },
                                    itemBuilder: (context) => [
                                      if (!card.isDefault)
                                        const PopupMenuItem(
                                          value: 'default',
                                          child: Text('Set as default'),
                                        ),
                                      const PopupMenuItem(
                                        value: 'remove',
                                        child: Text('Remove card', style: TextStyle(color: Color(0xFFD32F2F))),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            card.maskedNumber,
                            style: AppTheme.dmSans(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.white,
                              letterSpacing: 2,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'CARDHOLDER',
                                    style: AppTheme.inter(fontSize: 9, color: AppColors.mutedGray),
                                  ),
                                  Text(
                                    card.holderName,
                                    style: AppTheme.inter(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.white,
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    'EXPIRES',
                                    style: AppTheme.inter(fontSize: 9, color: AppColors.mutedGray),
                                  ),
                                  Text(
                                    card.expiry,
                                    style: AppTheme.inter(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              const SizedBox(height: 28),

              // 3. Preferred Method Group
              _buildSectionHeader('Default Payment Option'),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.inputBorder),
                ),
                child: Column(
                  children: [
                    _buildRadioOption('Pay at restaurant', enabled: true),
                    const Divider(height: 1, color: AppColors.inputBorder),
                    _buildRadioOption('eSewa', enabled: _wallets.firstWhere((w) => w.id == '1').isLinked),
                    const Divider(height: 1, color: AppColors.inputBorder),
                    _buildRadioOption('Khalti', enabled: _wallets.firstWhere((w) => w.id == '2').isLinked),
                    const Divider(height: 1, color: AppColors.inputBorder),
                    _buildRadioOption('Saved Card', enabled: _cards.isNotEmpty),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // 4. Payment History Section
              _buildSectionHeader('Payment History'),
              const SizedBox(height: 12),
              if (_transactions.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.inputBorder),
                  ),
                  child: Center(
                    child: Text(
                      'No recent transactions',
                      style: AppTheme.inter(fontSize: 14, color: AppColors.mutedGray),
                    ),
                  ),
                )
              else
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.inputBorder),
                  ),
                  child: Column(
                    children: _transactions.asMap().entries.map((entry) {
                      final index = entry.key;
                      final tx = entry.value;
                      final isLast = index == _transactions.length - 1;

                      return Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            child: Row(
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: const BoxDecoration(
                                    color: AppColors.softCreamCard,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.receipt_long_rounded,
                                    size: 20,
                                    color: AppColors.burntOrange,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        tx.restaurantName,
                                        style: AppTheme.inter(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textCharcoal,
                                        ),
                                      ),
                                      Text(
                                        tx.date,
                                        style: AppTheme.inter(
                                          fontSize: 12,
                                          color: AppColors.mutedGray,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      tx.amount,
                                      style: AppTheme.dmSans(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.textCharcoal,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: tx.status == 'Paid'
                                            ? AppColors.moodSage
                                            : const Color(0xFFFFEBEE),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        tx.status,
                                        style: AppTheme.inter(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: tx.status == 'Paid'
                                              ? AppColors.availabilityGreen
                                              : const Color(0xFFD32F2F),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          if (!isLast)
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16),
                              child: Divider(height: 1, color: AppColors.inputBorder),
                            ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              const SizedBox(height: 28),

              // 5. Security Note Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.softCreamCard,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.inputBorder),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.lock_outline_rounded, color: AppColors.burntOrange, size: 22),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Your payment details are encrypted. Boo-KAA never stores your full card number or CVV.',
                        style: AppTheme.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textCharcoal,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: AppTheme.inter(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: AppColors.textCharcoal,
        letterSpacing: -0.3,
      ),
    );
  }

  Widget _buildRadioOption(String value, {required bool enabled}) {
    final isSelected = _selectedPaymentMethod == value;
    return InkWell(
      onTap: enabled
          ? () {
              HapticFeedback.selectionClick();
              setState(() => _selectedPaymentMethod = value);
            }
          : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(
              isSelected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: enabled
                  ? (isSelected ? AppColors.primaryOrange : AppColors.mutedGray)
                  : AppColors.inputBorder,
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                value,
                style: AppTheme.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: enabled ? AppColors.textCharcoal : AppColors.mutedGray,
                ),
              ),
            ),
            if (!enabled)
              Text(
                'Unavailable',
                style: AppTheme.inter(
                  fontSize: 12,
                  color: AppColors.mutedGray,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
