import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:boo_kaa/view/Authenciation/customer_authentication/auth_screens.dart';
import 'package:boo_kaa/app_theme.dart';
import 'package:boo_kaa/model/customer/user_model.dart';
import 'package:boo_kaa/viewmodel/customer/user_view_model.dart';
import 'avatar_picker_sheet.dart';
import 'bookings_page.dart';
import 'package:boo_kaa/view/customer/widgets/profile_widgets.dart';
import 'reviews_page.dart';
import 'saved_page.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final String _memberSince = 'Member since 2026';
  File? _profilePhotoFile;

  List<BookingItem> _sampleBookings = [];
  List<SavedRestaurant> _sampleSaved = [];
  List<ReviewItem> _sampleReviews = [];

  bool _isVegetarianFriendly = false;
  RangeValues _budgetRange = const RangeValues(500, 2500);
  List<String> _favoriteCuisines = ['Nepali', 'Indian', 'Chinese'];
  int _defaultGroupSize = 2;

  bool _tableReadyAlerts = true;
  bool _queuePositionUpdates = true;
  bool _bookingReminders = true;
  bool _offersAndPromotions = false;

  String _selectedLanguage = 'English';

  @override
  void initState() {
    super.initState();
    _loadRealDatabaseData();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final vm = Provider.of<UserViewModel>(context, listen: false);
      if (vm.users == null) {
        final uid = vm.userId ?? FirebaseAuth.instance.currentUser?.uid;
        if (uid != null && uid.isNotEmpty) {
          await vm.getUserById(uid);
        }
      }
    });
  }

  Future<void> _loadRealDatabaseData() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      final userId = user?.uid ?? '';
      final userEmail = user?.email ?? '';

      // 1. Fetch ONLY registered restaurants from Firestore database
      final restSnapshot = await FirebaseFirestore.instance.collection('restaurants').get();
      List<SavedRestaurant> realSaved = [];

      if (restSnapshot.docs.isNotEmpty) {
        realSaved = restSnapshot.docs.map((doc) {
          final data = doc.data();
          final name = data['name'] as String? ?? 'Registered Restaurant';
          final cuisine = data['cuisine'] as String? ?? 'Nepali';
          final address = data['address'] as String? ?? 'Kathmandu';
          final category = data['category'] as String? ?? 'Fine Dining';
          final area = address.contains(',') ? address.split(',').last.trim() : address;

          return SavedRestaurant(
            id: doc.id,
            name: name,
            cuisine: cuisine,
            location: area,
            distance: 'Near you',
            rating: 4.8,
            reviewCount: 142,
            priceForTwo: 'Rs. 1,200 for two',
            availabilityText: 'Tables available',
            category: category,
          );
        }).toList();
      }

      // 2. Fetch real user bookings from Firestore database
      List<BookingItem> realBookings = [];
      if (userId.isNotEmpty || userEmail.isNotEmpty) {
        final bookingSnapshot = await FirebaseFirestore.instance
            .collection('bookings')
            .where('userId', isEqualTo: userId.isNotEmpty ? userId : userEmail)
            .get();

        if (bookingSnapshot.docs.isNotEmpty) {
          realBookings = bookingSnapshot.docs.map((doc) {
            final data = doc.data();
            final statusStr = (data['status'] as String? ?? 'upcoming').toLowerCase();
            BookingStatus status = BookingStatus.upcoming;
            if (statusStr == 'completed') status = BookingStatus.completed;
            if (statusStr == 'cancelled') status = BookingStatus.cancelled;

            return BookingItem(
              id: doc.id,
              restaurantName: data['restaurantName'] as String? ?? 'Registered Restaurant',
              location: data['location'] as String? ?? 'Kathmandu',
              bookingId: data['bookingId'] as String? ?? doc.id,
              date: data['date'] as String? ?? 'Today',
              time: data['time'] as String? ?? '07:00 PM',
              guests: (data['guests'] as num?)?.toInt() ?? 2,
              status: status,
            );
          }).toList();
        }
      }

      // 3. Fetch real user reviews from Firestore database
      List<ReviewItem> realReviews = [];
      if (userId.isNotEmpty) {
        final reviewSnapshot = await FirebaseFirestore.instance
            .collection('reviews')
            .where('userId', isEqualTo: userId)
            .get();

        if (reviewSnapshot.docs.isNotEmpty) {
          realReviews = reviewSnapshot.docs.map((doc) {
            final data = doc.data();
            return ReviewItem(
              id: doc.id,
              restaurantName: data['restaurantName'] as String? ?? 'Registered Restaurant',
              date: data['date'] as String? ?? 'Recent',
              rating: (data['rating'] as num?)?.toDouble() ?? 5.0,
              text: data['text'] as String? ?? '',
            );
          }).toList();
        }
      }

      if (mounted) {
        setState(() {
          _sampleSaved = realSaved;
          _sampleBookings = realBookings;
          _sampleReviews = realReviews;
        });
      }
    } catch (e) {
      debugPrint('Error loading Firestore database data: $e');
    }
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

  void _openAvatarPickerModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => AvatarPickerSheet(
        hasCurrentPhoto: _profilePhotoFile != null,
        onPhotoSelected: (file) {
          setState(() => _profilePhotoFile = file);
          _showSnackBar('Profile photo updated');
        },
        onPhotoRemoved: () {
          setState(() => _profilePhotoFile = null);
          _showSnackBar('Photo removed');
        },
        onError: (err) => _showSnackBar(err),
      ),
    );
  }

  void _navigateToBookings() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BookingsPage(
          initialBookings: _sampleBookings,
          onBookingsUpdated: (updatedList) {
            setState(() {
              _sampleBookings = updatedList;
            });
          },
          onReviewAdded: (newReview) {
            setState(() {
              _sampleReviews.insert(0, newReview);
            });
          },
        ),
      ),
    );
  }

  void _navigateToSaved() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SavedPage(
          initialSavedList: _sampleSaved,
          onListUpdated: (updatedList) {
            setState(() {
              _sampleSaved = updatedList;
            });
          },
        ),
      ),
    );
  }

  void _navigateToReviews() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReviewsPage(
          initialReviews: _sampleReviews,
          onReviewsUpdated: (updatedList) {
            setState(() {
              _sampleReviews = updatedList;
            });
          },
        ),
      ),
    );
  }

  void _openEditProfileModal() {
    final vm = Provider.of<UserViewModel>(context, listen: false);
    final user = vm.users;
    final authUser = FirebaseAuth.instance.currentUser;
    final authName = authUser?.displayName ?? (authUser?.email != null ? authUser!.email!.split('@').first : '');
    final authEmail = authUser?.email ?? '';
    final currentName = (user?.name != null && user!.name.isNotEmpty) ? user.name : (authName.isNotEmpty ? authName : 'User');
    final currentEmail = (user?.email != null && user!.email.isNotEmpty) ? user.email : (authEmail.isNotEmpty ? authEmail : 'user@example.com');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => EditProfileBottomSheet(
        initialName: currentName,
        initialEmail: currentEmail,
        onSave: (newName, newEmail) async {
          final userId = vm.userId ?? FirebaseAuth.instance.currentUser?.uid;
          if (userId != null && userId.isNotEmpty) {
            final updatedModel = UserModel(
              id: userId,
              name: newName,
              contact: user?.contact ?? '',
              email: newEmail,
            );
            await vm.updateUser(userId, updatedModel);
          }
          _showSnackBar('Profile updated');
        },
      ),
    );
  }

  void _openBudgetModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => BudgetBottomSheet(
        initialValues: _budgetRange,
        onSave: (newRange) {
          setState(() => _budgetRange = newRange);
          _showSnackBar('Preferences updated');
        },
      ),
    );
  }

  void _openCuisineModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => CuisineBottomSheet(
        initialSelected: _favoriteCuisines,
        onSave: (newList) {
          setState(() => _favoriteCuisines = newList);
          _showSnackBar('Preferences updated');
        },
      ),
    );
  }

  void _openLanguageModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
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
            Text(
              'Select Language',
              style: AppTheme.dmSans(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.textCharcoal,
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              tileColor: _selectedLanguage == 'English' ? AppColors.softCreamCard : AppColors.white,
              title: Text('English', style: AppTheme.inter(fontWeight: FontWeight.w600)),
              trailing: _selectedLanguage == 'English'
                  ? const Icon(Icons.check_circle_rounded, color: AppColors.primaryOrange)
                  : null,
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _selectedLanguage = 'English');
                Navigator.pop(ctx);
                _showSnackBar('Language set to English');
              },
            ),
            const SizedBox(height: 8),
            ListTile(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              tileColor: _selectedLanguage == 'Nepali' ? AppColors.softCreamCard : AppColors.white,
              title: Text('नेपाली (Nepali)', style: AppTheme.inter(fontWeight: FontWeight.w600)),
              trailing: _selectedLanguage == 'Nepali'
                  ? const Icon(Icons.check_circle_rounded, color: AppColors.primaryOrange)
                  : null,
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _selectedLanguage = 'Nepali');
                Navigator.pop(ctx);
                _showSnackBar('Language set to Nepali');
              },
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgCream,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          'Log Out',
          style: AppTheme.dmSans(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textCharcoal,
          ),
        ),
        content: Text(
          'Are you sure you want to log out of Boo-KAA?',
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
            onPressed: () async {
              Navigator.pop(ctx);
              final vm = Provider.of<UserViewModel>(context, listen: false);
              await vm.signOut();
              if (!mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const WelcomeScreen()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD32F2F),
              foregroundColor: AppColors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            child: Text(
              'Log Out',
              style: AppTheme.inter(fontWeight: FontWeight.w700, color: AppColors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<UserViewModel>();
    final user = vm.users;
    final authUser = FirebaseAuth.instance.currentUser;
    final authName = authUser?.displayName ?? (authUser?.email != null ? authUser!.email!.split('@').first : '');
    final authEmail = authUser?.email ?? '';

    final displayName = (user?.name != null && user!.name.isNotEmpty)
        ? user.name
        : (authName.isNotEmpty ? authName : 'User');
    final displayEmail = (user?.email != null && user!.email.isNotEmpty)
        ? user.email
        : (authEmail.isNotEmpty ? authEmail : 'user@example.com');

    final budgetText = 'Rs. ${_budgetRange.start.round()} - ${_budgetRange.end.round()}';
    final cuisineText = _favoriteCuisines.isEmpty ? 'None selected' : _favoriteCuisines.join(', ');

    final bookingsCount = _sampleBookings.where((b) => b.status != BookingStatus.cancelled).length;
    final savedCount = _sampleSaved.length;
    final reviewsCount = _sampleReviews.length;

    return Scaffold(
      backgroundColor: AppColors.bgCream,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: TweenAnimationBuilder<double>(
            duration: const Duration(milliseconds: 400),
            tween: Tween<double>(begin: 0.0, end: 1.0),
            builder: (context, value, child) {
              return Opacity(
                opacity: value,
                child: Transform.translate(
                  offset: Offset(0, 20 * (1 - value)),
                  child: child,
                ),
              );
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'YOUR SPACE',
                  style: AppTheme.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.burntOrange,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Profile',
                  style: AppTheme.dmSans(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textCharcoal,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 20),

                ProfileHeaderCard(
                  name: displayName,
                  email: displayEmail,
                  memberSince: _memberSince,
                  photoFile: _profilePhotoFile,
                  onEditPressed: _openEditProfileModal,
                  onAvatarPressed: _openAvatarPickerModal,
                ),
                const SizedBox(height: 20),

                Row(
                  children: [
                    StatCard(
                      label: 'Bookings',
                      value: '$bookingsCount',
                      icon: Icons.calendar_today_rounded,
                      onTap: _navigateToBookings,
                    ),
                    const SizedBox(width: 12),
                    StatCard(
                      label: 'Saved',
                      value: '$savedCount',
                      icon: Icons.bookmark_border_rounded,
                      onTap: _navigateToSaved,
                    ),
                    const SizedBox(width: 12),
                    StatCard(
                      label: 'Reviews',
                      value: '$reviewsCount',
                      icon: Icons.star_border_rounded,
                      onTap: _navigateToReviews,
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                const SectionHeader(title: 'Dining Preferences'),
                Text(
                  'Used by Boo-KAA AI to suggest places for you.',
                  style: AppTheme.inter(fontSize: 13, color: AppColors.mutedGray),
                ),
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.inputBorder, width: 1),
                  ),
                  child: Column(
                    children: [
                      PreferenceTile(
                        icon: Icons.eco_outlined,
                        title: 'Vegetarian friendly',
                        switchValue: _isVegetarianFriendly,
                        onSwitchChanged: (val) {
                          setState(() => _isVegetarianFriendly = val);
                          _showSnackBar('Preferences updated');
                        },
                      ),
                      PreferenceTile(
                        icon: Icons.payments_outlined,
                        title: 'Budget per person',
                        valueText: budgetText,
                        onTap: _openBudgetModal,
                      ),
                      PreferenceTile(
                        icon: Icons.restaurant_outlined,
                        title: 'Favorite cuisines',
                        valueText: cuisineText.length > 20
                            ? '${cuisineText.substring(0, 18)}...'
                            : cuisineText,
                        onTap: _openCuisineModal,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: const BoxDecoration(
                                color: AppColors.bgCream,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.group_outlined,
                                size: 20,
                                color: AppColors.burntOrange,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                'Default group size',
                                style: AppTheme.inter(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textCharcoal,
                                ),
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                color: AppColors.softCreamCard,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.inputBorder),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                                    icon: const Icon(Icons.remove, size: 18, color: AppColors.textCharcoal),
                                    onPressed: _defaultGroupSize > 1
                                        ? () {
                                            HapticFeedback.selectionClick();
                                            setState(() => _defaultGroupSize--);
                                            _showSnackBar('Preferences updated');
                                          }
                                        : null,
                                  ),
                                  Text(
                                    '$_defaultGroupSize',
                                    style: AppTheme.dmSans(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.burntOrange,
                                    ),
                                  ),
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                                    icon: const Icon(Icons.add, size: 18, color: AppColors.textCharcoal),
                                    onPressed: _defaultGroupSize < 20
                                        ? () {
                                            HapticFeedback.selectionClick();
                                            setState(() => _defaultGroupSize++);
                                            _showSnackBar('Preferences updated');
                                          }
                                        : null,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                const SectionHeader(title: 'Notifications'),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.inputBorder, width: 1),
                  ),
                  child: Column(
                    children: [
                      PreferenceTile(
                        icon: Icons.table_restaurant_outlined,
                        title: 'Table ready alerts',
                        switchValue: _tableReadyAlerts,
                        onSwitchChanged: (val) => setState(() => _tableReadyAlerts = val),
                      ),
                      PreferenceTile(
                        icon: Icons.format_list_numbered_rounded,
                        title: 'Queue position updates',
                        switchValue: _queuePositionUpdates,
                        onSwitchChanged: (val) => setState(() => _queuePositionUpdates = val),
                      ),
                      PreferenceTile(
                        icon: Icons.alarm_rounded,
                        title: 'Booking reminders',
                        switchValue: _bookingReminders,
                        onSwitchChanged: (val) => setState(() => _bookingReminders = val),
                      ),
                      PreferenceTile(
                        icon: Icons.local_offer_outlined,
                        title: 'Offers and promotions',
                        switchValue: _offersAndPromotions,
                        onSwitchChanged: (val) => setState(() => _offersAndPromotions = val),
                        showDivider: false,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                const SectionHeader(title: 'General'),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.inputBorder, width: 1),
                  ),
                  child: Column(
                    children: [
                      SettingsTile(
                        icon: Icons.bookmark_outline_rounded,
                        title: 'Saved restaurants',
                        onTap: _navigateToSaved,
                      ),
                      SettingsTile(
                        icon: Icons.history_rounded,
                        title: 'Booking history',
                        onTap: _navigateToBookings,
                      ),
                      SettingsTile(
                        icon: Icons.payment_outlined,
                        title: 'Payment methods',
                        onTap: () => _showSnackBar('Coming soon'),
                      ),
                      SettingsTile(
                        icon: Icons.language_rounded,
                        title: 'Language',
                        trailingText: _selectedLanguage,
                        onTap: _openLanguageModal,
                      ),
                      SettingsTile(
                        icon: Icons.help_outline_rounded,
                        title: 'Help and support',
                        onTap: () => _showSnackBar('Coming soon'),
                      ),
                      SettingsTile(
                        icon: Icons.info_outline_rounded,
                        title: 'About Boo-KAA',
                        showDivider: false,
                        onTap: () {
                          showAboutDialog(
                            context: context,
                            applicationName: 'Boo-KAA',
                            applicationVersion: 'v1.0.0',
                            applicationIcon: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(
                                color: AppColors.primaryOrange,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.restaurant_menu,
                                color: AppColors.textCharcoal,
                              ),
                            ),
                            children: [
                              const SizedBox(height: 12),
                              Text(
                                'Boo-KAA is Kathmandu Valley’s premier restaurant table booking platform. Good food. Better plans.',
                                style: AppTheme.inter(fontSize: 13),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton.icon(
                    onPressed: _showLogoutDialog,
                    icon: const Icon(Icons.logout_rounded, size: 18, color: Color(0xFFD32F2F)),
                    label: Text(
                      'Log Out',
                      style: AppTheme.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFD32F2F),
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: AppColors.white,
                      side: const BorderSide(color: Color(0xFFFFCDD2), width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),

                Center(
                  child: Text(
                    'Boo-KAA v1.0.0',
                    style: AppTheme.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.mutedGray,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
