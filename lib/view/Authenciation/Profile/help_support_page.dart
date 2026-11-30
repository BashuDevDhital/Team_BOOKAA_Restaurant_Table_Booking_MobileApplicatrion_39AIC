import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../Widgets/app_theme.dart';

// =============================================================================
// FAQ MODEL & DATA
// =============================================================================

class FaqItem {
  final String id;
  final String category;
  final String question;
  final String answer;

  FaqItem({
    required this.id,
    required this.category,
    required this.question,
    required this.answer,
  });
}

// =============================================================================
// HELP AND SUPPORT PAGE
// =============================================================================

class HelpSupportPage extends StatefulWidget {
  const HelpSupportPage({super.key});

  @override
  State<HelpSupportPage> createState() => _HelpSupportPageState();
}

class _HelpSupportPageState extends State<HelpSupportPage> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';
  String _searchQuery = '';

  late List<FaqItem> _allFaqs;

  @override
  void initState() {
    super.initState();
    _initFaqs();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _initFaqs() {
    _allFaqs = [
      FaqItem(
        id: '1',
        category: 'Booking',
        question: 'How do I cancel a booking?',
        answer: 'Free cancellation is available up to 2 hours before your reserved time slot via My Bookings.',
      ),
      FaqItem(
        id: '2',
        category: 'Queue',
        question: 'How does the digital queue work?',
        answer: 'Once you check in or join the line near the restaurant, Boo-KAA tracks live queue positions and sends real-time notifications when your table is ready.',
      ),
      FaqItem(
        id: '3',
        category: 'Booking',
        question: 'Where do I see my table suggestion?',
        answer: 'On the Home screen or booking confirmation page, Boo-KAA AI presents personalized table recommendations based on your group size and mood.',
      ),
      FaqItem(
        id: '4',
        category: 'Booking',
        question: 'How do pre-orders work?',
        answer: 'You can select your favorite dishes while reserving your table so the kitchen starts preparing prior to your arrival.',
      ),
      FaqItem(
        id: '5',
        category: 'Payments',
        question: 'Which payment methods are supported?',
        answer: 'We support digital wallets (eSewa, Khalti, IME Pay), major credit/debit cards (Visa, Mastercard), and Pay at Restaurant.',
      ),
      FaqItem(
        id: '6',
        category: 'Account',
        question: 'How do I change my email or name?',
        answer: 'Go to Profile -> Edit Profile to update your full name or email address anytime.',
      ),
      FaqItem(
        id: '7',
        category: 'Booking',
        question: 'How does the Boo-KAA AI choose restaurants?',
        answer: 'Boo-KAA AI uses your budget per person, dietary preferences (such as Vegetarian), and mood selection to curate best-fit spots.',
      ),
      FaqItem(
        id: '8',
        category: 'Booking',
        question: 'What if I arrive late for my reservation?',
        answer: 'Tables are held for 15 minutes past your booking time before being released to waiting guests.',
      ),
      FaqItem(
        id: '9',
        category: 'Payments',
        question: 'Are pre-order deposits refundable?',
        answer: 'Yes, full refunds are processed automatically for cancellations made at least 2 hours prior to reservation time.',
      ),
      FaqItem(
        id: '10',
        category: 'Account',
        question: 'How do I review a restaurant?',
        answer: 'After completing a dining visit, go to My Bookings -> Past Bookings and tap \'Write Review\' to share your experience.',
      ),
    ];
  }

  void _showSnackBar(String message) {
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
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _launchUrl(String urlString) async {
    final Uri uri = Uri.parse(urlString);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        _showSnackBar("Couldn't open $urlString");
      }
    } catch (_) {
      _showSnackBar("Couldn't open $urlString");
    }
  }

  // Report a Problem Sheet
  void _openReportProblemSheet() {
    String selectedCategory = 'Booking issue';
    final descController = TextEditingController();
    String? descError;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final textLen = descController.text.length;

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
                      'Report a Problem',
                      style: AppTheme.dmSans(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textCharcoal,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Let us know what went wrong so we can fix it quickly.',
                      style: AppTheme.inter(fontSize: 13, color: AppColors.mutedGray),
                    ),
                    const SizedBox(height: 20),

                    // Dropdown
                    Text(
                      'Problem Category',
                      style: AppTheme.inter(fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.inputBorder),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: selectedCategory,
                          isExpanded: true,
                          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.burntOrange),
                          items: ['Booking issue', 'Payment issue', 'App bug', 'Other']
                              .map((cat) => DropdownMenuItem(
                                    value: cat,
                                    child: Text(cat, style: AppTheme.inter(fontWeight: FontWeight.w600)),
                                  ))
                              .toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setSheetState(() => selectedCategory = val);
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Description Field
                    Text(
                      'Description',
                      style: AppTheme.inter(fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: descError != null ? const Color(0xFFD32F2F) : AppColors.inputBorder,
                        ),
                      ),
                      child: TextField(
                        controller: descController,
                        maxLines: 4,
                        maxLength: 300,
                        onChanged: (_) => setSheetState(() => descError = null),
                        style: AppTheme.inter(fontSize: 14),
                        decoration: InputDecoration(
                          hintText: 'Describe the issue (at least 15 characters)...',
                          hintStyle: AppTheme.inter(color: AppColors.mutedGray),
                          border: InputBorder.none,
                          counterText: '$textLen/300',
                        ),
                      ),
                    ),
                    if (descError != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        descError!,
                        style: AppTheme.inter(fontSize: 12, color: const Color(0xFFD32F2F), fontWeight: FontWeight.w500),
                      ),
                    ],
                    const SizedBox(height: 16),

                    // Attach Screenshot Button
                    OutlinedButton.icon(
                      onPressed: () => _showSnackBar('Coming soon'),
                      icon: const Icon(Icons.attach_file_rounded, size: 18, color: AppColors.textCharcoal),
                      label: Text(
                        'Attach Screenshot',
                        style: AppTheme.inter(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textCharcoal),
                      ),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: AppColors.white,
                        side: const BorderSide(color: AppColors.inputBorder),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                    const SizedBox(height: 24),

                    PrimaryButton(
                      label: 'Submit Ticket',
                      onPressed: () {
                        if (descController.text.trim().length < 15) {
                          setSheetState(() {
                            descError = 'Description must be at least 15 characters long';
                          });
                          return;
                        }

                        Navigator.pop(ctx);
                        _showTicketSuccessDialog();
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

  void _showTicketSuccessDialog() {
    final ticketNo = 'TKT-${1000 + (DateTime.now().millisecondsSinceEpoch % 8999)}';
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgCream,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: AppColors.availabilityGreen, size: 28),
            const SizedBox(width: 10),
            Text(
              'Ticket Created',
              style: AppTheme.dmSans(fontSize: 20, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your problem report has been submitted successfully.',
              style: AppTheme.inter(fontSize: 14, color: AppColors.textCharcoal),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.softCreamCard,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Ticket Number:', style: AppTheme.inter(fontSize: 13, color: AppColors.mutedGray)),
                  Text(
                    ticketNo,
                    style: AppTheme.dmSans(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.burntOrange),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryOrange,
              foregroundColor: AppColors.textCharcoal,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            child: Text('Done', style: AppTheme.inter(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  // In-App Chat Modal Sheet
  void _openChatSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const _InAppChatSheet(),
    );
  }

  // Terms / Privacy Sheet
  void _openDocumentSheet(String title, List<String> paragraphs) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: AppColors.bgCream,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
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
            const SizedBox(height: 16),
            Text(
              title,
              style: AppTheme.dmSans(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textCharcoal),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: paragraphs.map((p) => Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(
                      p,
                      style: AppTheme.inter(fontSize: 14, height: 1.5, color: AppColors.textCharcoal),
                    ),
                  )).toList(),
                ),
              ),
            ),
            PrimaryButton(
              label: 'Close',
              onPressed: () => Navigator.pop(ctx),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Filter FAQs
    final filteredFaqs = _allFaqs.where((faq) {
      final matchesCategory = _selectedCategory == 'All' || faq.category == _selectedCategory;
      final query = _searchQuery.toLowerCase().trim();
      final matchesQuery = query.isEmpty ||
          faq.question.toLowerCase().contains(query) ||
          faq.answer.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.bgCream,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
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
                          "WE'RE HERE TO HELP",
                          style: AppTheme.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.burntOrange,
                            letterSpacing: 1.2,
                          ),
                        ),
                        Text(
                          'Help and support',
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
              const SizedBox(height: 20),

              // Search Bar
              Container(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.inputBorder),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) {
                    setState(() => _searchQuery = val);
                  },
                  style: AppTheme.inter(fontSize: 15),
                  decoration: InputDecoration(
                    hintText: 'Search help articles...',
                    hintStyle: AppTheme.inter(color: AppColors.mutedGray),
                    prefixIcon: const Icon(Icons.search_rounded, color: AppColors.burntOrange),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Quick Action Row (3 Cards)
              Row(
                children: [
                  _buildQuickCard(
                    icon: Icons.phone_in_talk_rounded,
                    label: 'Call us',
                    onTap: () => _launchUrl('tel:+97714234567'),
                  ),
                  const SizedBox(width: 12),
                  _buildQuickCard(
                    icon: Icons.mail_outline_rounded,
                    label: 'Email us',
                    onTap: () => _launchUrl('mailto:support@bookaa.app?subject=Boo-KAA%20Support%20Inquiry'),
                  ),
                  const SizedBox(width: 12),
                  _buildQuickCard(
                    icon: Icons.chat_bubble_outline_rounded,
                    label: 'Chat',
                    onTap: _openChatSheet,
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // Category Filter Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: ['All', 'Booking', 'Queue', 'Payments', 'Account'].map((cat) {
                    final isSelected = _selectedCategory == cat;
                    return Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: ChoiceChip(
                        label: Text(
                          cat,
                          style: AppTheme.inter(
                            fontSize: 13,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: AppColors.textCharcoal,
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: AppColors.primaryOrange,
                        backgroundColor: AppColors.white,
                        side: BorderSide(
                          color: isSelected ? AppColors.primaryOrange : AppColors.inputBorder,
                        ),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        onSelected: (_) {
                          HapticFeedback.selectionClick();
                          setState(() => _selectedCategory = cat);
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 20),

              // FAQ Section Title
              Text(
                'Frequently Asked Questions',
                style: AppTheme.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textCharcoal,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 12),

              // FAQ Items or Empty State
              if (filteredFaqs.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.inputBorder),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.search_off_rounded, size: 40, color: AppColors.mutedGray),
                      const SizedBox(height: 12),
                      Text(
                        'No answers found',
                        style: AppTheme.inter(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textCharcoal),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Try searching with different keywords or contact our team.',
                        style: AppTheme.inter(fontSize: 13, color: AppColors.mutedGray),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _openChatSheet,
                        icon: const Icon(Icons.support_agent_rounded, size: 18, color: AppColors.textCharcoal),
                        label: Text('Contact Support', style: AppTheme.inter(fontWeight: FontWeight.w700, color: AppColors.textCharcoal)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryOrange,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ],
                  ),
                )
              else
                Column(
                  children: filteredFaqs.map((faq) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.inputBorder),
                      ),
                      child: Theme(
                        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                        child: ExpansionTile(
                          iconColor: AppColors.burntOrange,
                          collapsedIconColor: AppColors.textCharcoal,
                          title: Text(
                            faq.question,
                            style: AppTheme.inter(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textCharcoal,
                            ),
                          ),
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    faq.answer,
                                    style: AppTheme.inter(
                                      fontSize: 14,
                                      height: 1.45,
                                      color: AppColors.textCharcoal,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  const Divider(height: 1, color: AppColors.inputBorder),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Text(
                                        'Was this helpful?',
                                        style: AppTheme.inter(fontSize: 12, color: AppColors.mutedGray),
                                      ),
                                      const Spacer(),
                                      IconButton(
                                        icon: const Icon(Icons.thumb_up_outlined, size: 18, color: AppColors.mutedGray),
                                        onPressed: () {
                                          HapticFeedback.selectionClick();
                                          _showSnackBar('Thanks for your feedback!');
                                        },
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.thumb_down_outlined, size: 18, color: AppColors.mutedGray),
                                        onPressed: () {
                                          HapticFeedback.selectionClick();
                                          _showSnackBar('Thanks for your feedback!');
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              const SizedBox(height: 28),

              // Report a Problem Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.darkCard,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.primaryOrange,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.bug_report_outlined, color: AppColors.textCharcoal, size: 24),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Found an issue?',
                            style: AppTheme.dmSans(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.white),
                          ),
                          Text(
                            'Report a bug or problem to our tech team',
                            style: AppTheme.inter(fontSize: 12, color: AppColors.mutedGray),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      onPressed: _openReportProblemSheet,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.white,
                        foregroundColor: AppColors.textCharcoal,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: Text('Report', style: AppTheme.inter(fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Footer Section
              Center(
                child: Column(
                  children: [
                    Text(
                      'Support Hours: Daily 9:00 AM - 9:00 PM (NPT)',
                      style: AppTheme.inter(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.mutedGray),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        GestureDetector(
                          onTap: () => _openDocumentSheet('Terms of Service', [
                            '1. Introduction: Welcome to Boo-KAA. By using our application, you agree to comply with these terms.',
                            '2. Table Reservations: Bookings held through Boo-KAA are subject to restaurant availability. Tables are held for 15 minutes past reservation time.',
                            '3. Cancellations & Deposits: Free cancellation is available up to 2 hours prior to reservation. Late cancellations may forfeit deposits.',
                            '4. User Conduct: Users must provide accurate account information and treat restaurant staff with respect.',
                          ]),
                          child: Text(
                            'Terms of Service',
                            style: AppTheme.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.burntOrange,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Text('•', style: AppTheme.inter(color: AppColors.mutedGray)),
                        const SizedBox(width: 16),
                        GestureDetector(
                          onTap: () => _openDocumentSheet('Privacy Policy', [
                            '1. Data Collection: We collect account information, device location, and dining preferences to personalize your experience.',
                            '2. Encryption: All payment method details are handled through encrypted channels. Boo-KAA never stores CVV or full card numbers.',
                            '3. Usage: Information is exclusively used for booking facilitation, queue updates, and AI restaurant recommendations.',
                            '4. Your Rights: You can request account data deletion or update your information at any time via Profile settings.',
                          ]),
                          child: Text(
                            'Privacy Policy',
                            style: AppTheme.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.burntOrange,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Boo-KAA v1.0.0',
                      style: AppTheme.inter(fontSize: 12, color: AppColors.mutedGray),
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

  Widget _buildQuickCard({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.inputBorder),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(
                  color: AppColors.softCreamCard,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: AppColors.burntOrange, size: 22),
              ),
              const SizedBox(height: 10),
              Text(
                label,
                style: AppTheme.inter(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textCharcoal),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// IN-APP CHAT BOTTOM SHEET
// =============================================================================

class _InAppChatSheet extends StatefulWidget {
  const _InAppChatSheet();

  @override
  State<_InAppChatSheet> createState() => _InAppChatSheetState();
}

class _InAppChatSheetState extends State<_InAppChatSheet> {
  final List<Map<String, dynamic>> _messages = [
    {
      'sender': 'bot',
      'text': 'Namaste! I\'m Boo-KAA Support Assistant. How can we help you today?',
    },
  ];

  final TextEditingController _chatController = TextEditingController();
  bool _isTyping = false;

  @override
  void dispose() {
    _chatController.dispose();
    super.dispose();
  }

  void _sendMessage(String text) {
    if (text.trim().isEmpty) return;

    setState(() {
      _messages.add({'sender': 'user', 'text': text.trim()});
      _isTyping = true;
    });

    _chatController.clear();

    Timer(const Duration(milliseconds: 1000), () {
      if (mounted) {
        setState(() {
          _isTyping = false;
          _messages.add({
            'sender': 'bot',
            'text': 'Thank you for reaching out! A Boo-KAA support representative will review your message and assist you shortly.',
          });
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.82,
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: const BoxDecoration(
        color: AppColors.bgCream,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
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
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: AppColors.primaryOrange,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.support_agent_rounded, color: AppColors.textCharcoal, size: 22),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Boo-KAA Support Chat',
                      style: AppTheme.dmSans(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textCharcoal),
                    ),
                    Text(
                      'Typical response time: < 2 mins',
                      style: AppTheme.inter(fontSize: 12, color: AppColors.availabilityGreen),
                    ),
                  ],
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.inputBorder),

          // Messages List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              physics: const BouncingScrollPhysics(),
              itemCount: _messages.length + (_isTyping ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _messages.length && _isTyping) {
                  return Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.inputBorder),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(
                            width: 12,
                            height: 12,
                            child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.burntOrange),
                          ),
                          const SizedBox(width: 8),
                          Text('Support is typing...', style: AppTheme.inter(fontSize: 13, color: AppColors.mutedGray)),
                        ],
                      ),
                    ),
                  );
                }

                final msg = _messages[index];
                final isUser = msg['sender'] == 'user';

                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                    decoration: BoxDecoration(
                      color: isUser ? AppColors.primaryOrange : AppColors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: isUser ? null : Border.all(color: AppColors.inputBorder),
                    ),
                    child: Text(
                      msg['text'] as String,
                      style: AppTheme.inter(
                        fontSize: 14,
                        color: AppColors.textCharcoal,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Quick Replies Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: ['Cancel a booking', 'Payment help', 'Talk to a human'].map((chip) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ActionChip(
                    label: Text(chip, style: AppTheme.inter(fontSize: 12, fontWeight: FontWeight.w600)),
                    backgroundColor: AppColors.softCreamCard,
                    side: const BorderSide(color: AppColors.inputBorder),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    onPressed: () => _sendMessage(chip),
                  ),
                );
              }).toList(),
            ),
          ),

          // Text Input Box
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: AppColors.white,
              border: Border(top: BorderSide(color: AppColors.inputBorder)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _chatController,
                    style: AppTheme.inter(fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Type your message...',
                      hintStyle: AppTheme.inter(color: AppColors.mutedGray),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send_rounded, color: AppColors.primaryOrange),
                  onPressed: () => _sendMessage(_chatController.text),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
