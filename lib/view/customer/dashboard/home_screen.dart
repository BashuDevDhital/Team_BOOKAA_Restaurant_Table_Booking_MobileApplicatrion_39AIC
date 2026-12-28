import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:boo_kaa/app_theme.dart';
import 'package:boo_kaa/viewmodel/customer/user_view_model.dart';
import 'ai_recommendation_screen.dart';
import 'explore_screen.dart';
import 'package:boo_kaa/view/customer/profile/profile_screen.dart';
import 'package:boo_kaa/view/customer/profile/bookings_page.dart';
import 'package:boo_kaa/view/customer/profile/book_table_screen.dart';

class RestaurantModel {
  final String id;
  final String name;
  final String category;
  final String cuisineAndDistance;
  final double rating;
  final int reviewCount;
  final String imagePath;
  final String availabilityText;
  final String address;
  final String cuisine;
  final List<String> photos;
  bool isFavorite;

  RestaurantModel({
    required this.id,
    required this.name,
    required this.category,
    required this.cuisineAndDistance,
    required this.rating,
    required this.reviewCount,
    required this.imagePath,
    required this.availabilityText,
    this.address = '',
    this.cuisine = '',
    this.photos = const [],
    this.isFavorite = false,
  });
}

class HomeScreen extends StatefulWidget {
  final String userName;

  const HomeScreen({
    super.key,
    this.userName = '',
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  int _selectedMoodIndex = 2; // Default to Fine Dining (index 2)

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  static final List<RestaurantModel> _defaultThapa = [
    RestaurantModel(
      id: 'thapa_rest_01',
      name: 'Thapa Restaurant',
      category: 'Fine Dining',
      cuisineAndDistance: 'Fine Dining • Nepali • Thamel',
      rating: 4.8,
      reviewCount: 142,
      imagePath: 'assets/images/img_5.png',
      availabilityText: 'Tables available',
      address: 'Thamel Marg, Ward 26, Kathmandu',
      cuisine: 'Nepali',
      photos: ['assets/images/img_5.png', 'assets/images/img.png'],
      isFavorite: false,
    ),
  ];

  List<BookingItem> _userBookings = [
    BookingItem(
      id: 'b1',
      restaurantName: 'Thapa Restaurant',
      location: 'Thamel, Kathmandu',
      bookingId: 'BK-1024',
      date: 'Today, 26 Dec',
      time: '07:00 PM',
      guests: 2,
      status: BookingStatus.upcoming,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgCream,
      body: SafeArea(
        child: IndexedStack(
          index: _selectedIndex,
          children: [
            _buildHomeBody(),
            const ExploreScreen(),
            BookingsPage(
              initialBookings: _userBookings,
              onBookingsUpdated: (updatedList) {
                setState(() {
                  _userBookings = updatedList;
                });
              },
            ),
            const ProfileScreen(),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.white,
          border: Border(
            top: BorderSide(
              color: AppColors.inputBorder,
              width: 1,
            ),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          backgroundColor: AppColors.white,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: AppColors.primaryOrange,
          unselectedItemColor: AppColors.mutedGray,
          selectedLabelStyle: AppTheme.dmSans(
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
          unselectedLabelStyle: AppTheme.dmSans(
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.search_rounded),
              activeIcon: Icon(Icons.search_rounded),
              label: 'Explore',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_today_outlined),
              activeIcon: Icon(Icons.calendar_today_rounded),
              label: 'My Bookings',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded),
              activeIcon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeBody() {
    final vm = context.watch<UserViewModel>();
    final authUser = FirebaseAuth.instance.currentUser;
    final authName = authUser?.displayName ?? (authUser?.email != null ? authUser!.email!.split('@').first : '');

    final activeUserName = (vm.users?.name != null && vm.users!.name.isNotEmpty)
        ? vm.users!.name
        : (authName.isNotEmpty
            ? authName
            : (widget.userName.isNotEmpty && widget.userName != 'Aayush' && widget.userName != 'User'
                ? widget.userName
                : 'Guest'));

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('restaurants').snapshots(),
      builder: (context, snapshot) {
        List<RestaurantModel> displayRestaurants = [];

        if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
          displayRestaurants = snapshot.data!.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final photosRaw = data['photos'] as List?;
            List<String> photosList = [];
            if (photosRaw != null && photosRaw.isNotEmpty) {
              photosList = photosRaw.map((e) => e.toString()).toList();
            }

            String photo = 'assets/images/img_5.png';
            if (photosList.isNotEmpty) {
              photo = photosList.first;
            } else if (data['photoPath'] != null && (data['photoPath'] as String).isNotEmpty) {
              photo = data['photoPath'] as String;
              photosList = [photo];
            }

            final category = data['category'] as String? ?? 'Fine Dining';
            final cuisine = data['cuisine'] as String? ?? 'Nepali';
            final address = data['address'] as String? ?? 'Kathmandu';
            final area = address.contains(',') ? address.split(',').last.trim() : address;

            return RestaurantModel(
              id: data['id'] ?? doc.id,
              name: data['name'] ?? 'Restaurant',
              category: category,
              cuisineAndDistance: '$category • $cuisine • $area',
              rating: 4.8,
              reviewCount: 142,
              imagePath: photo,
              availabilityText: 'Tables available',
              address: address,
              cuisine: cuisine,
              photos: photosList,
              isFavorite: false,
            );
          }).toList();
        } else {
          displayRestaurants = _defaultThapa;
        }

        final targetCategory = _MoodSection._moods[_selectedMoodIndex]['categoryName'].toString();

        final activeRestaurants = displayRestaurants.where((r) {
          return r.category.trim().toLowerCase() == targetCategory.trim().toLowerCase();
        }).toList();

        // Perform real-time dynamic search filter
        final cleanQuery = _searchQuery.trim().toLowerCase();
        final isSearching = cleanQuery.isNotEmpty;

        final matchingRestaurants = isSearching
            ? displayRestaurants.where((r) {
                final nameMatch = r.name.toLowerCase().contains(cleanQuery);
                final addressMatch = r.address.toLowerCase().contains(cleanQuery);
                final cuisineMatch = r.cuisine.toLowerCase().contains(cleanQuery);
                final categoryMatch = r.category.toLowerCase().contains(cleanQuery);
                final summaryMatch = r.cuisineAndDistance.toLowerCase().contains(cleanQuery);
                return nameMatch || addressMatch || cuisineMatch || categoryMatch || summaryMatch;
              }).toList()
            : <RestaurantModel>[];

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _HeaderRow(userName: activeUserName),
              const SizedBox(height: 20),
              _GreetingSection(userName: activeUserName),
              const SizedBox(height: 20),
              _SearchBarWidget(
                controller: _searchController,
                searchQuery: _searchQuery,
                onChanged: (val) {
                  setState(() {
                    _searchQuery = val;
                  });
                },
                onClear: () {
                  setState(() {
                    _searchController.clear();
                    _searchQuery = '';
                  });
                },
              ),
              if (isSearching) ...[
                const SizedBox(height: 24),
                _SearchResultsSection(
                  query: _searchQuery.trim(),
                  matchingRestaurants: matchingRestaurants,
                  onClearSearch: () {
                    setState(() {
                      _searchController.clear();
                      _searchQuery = '';
                    });
                  },
                ),
              ] else ...[
                const SizedBox(height: 20),
                _AiBannerCard(userName: activeUserName),
                const SizedBox(height: 28),
                _MoodSection(
                  selectedIndex: _selectedMoodIndex,
                  onSelect: (index) {
                    setState(() {
                      _selectedMoodIndex = index;
                    });
                  },
                ),
                const SizedBox(height: 28),
                _AvailableNearYouSection(
                  restaurants: activeRestaurants,
                  selectedCategoryName: targetCategory,
                  onFavoriteToggle: (index) {
                    setState(() {
                      activeRestaurants[index].isFavorite = !activeRestaurants[index].isFavorite;
                    });
                  },
                ),
              ],
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }
}

class _HeaderRow extends StatelessWidget {
  final String userName;

  const _HeaderRow({required this.userName});

  String _getInitials(String name) {
    final parts = name.trim().split(' ');
    if (parts.isEmpty || parts[0].isEmpty) return 'BK';
    if (parts.length == 1) {
      return parts[0].length >= 2
          ? parts[0].substring(0, 2).toUpperCase()
          : parts[0].toUpperCase();
    }
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.softCreamCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.inputBorder, width: 1),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: Image.asset(
              'assets/images/Boo-KAA Logo.png',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Image.asset(
                  'assets/images/boo_kaa_logo.png',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error2, stackTrace2) {
                    return Container(
                      color: AppColors.primaryOrange,
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.restaurant_menu_rounded,
                        color: AppColors.textCharcoal,
                        size: 22,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.location_on_rounded,
              color: AppColors.primaryOrange,
              size: 18,
            ),
            const SizedBox(width: 4),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Your location',
                  style: AppTheme.dmSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    color: AppColors.mutedGray,
                  ),
                ),
                Text(
                  'Kathmandu, Nepal',
                  style: AppTheme.dmSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textCharcoal,
                  ),
                ),
              ],
            ),
          ],
        ),
        Container(
          width: 44,
          height: 44,
          decoration: const BoxDecoration(
            color: AppColors.darkCard,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            _getInitials(userName),
            style: AppTheme.dmSans(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.white,
            ),
          ),
        ),
      ],
    );
  }
}

class _GreetingSection extends StatelessWidget {
  final String userName;

  const _GreetingSection({required this.userName});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Namaste, $userName',
          style: AppTheme.dmSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.burntOrange,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Where are we\neating today?',
          style: AppTheme.dmSans(
            fontSize: 32,
            fontWeight: FontWeight.w800,
            color: AppColors.textCharcoal,
            height: 1.15,
          ),
        ),
      ],
    );
  }
}

class _SearchBarWidget extends StatelessWidget {
  final TextEditingController controller;
  final String searchQuery;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const _SearchBarWidget({
    required this.controller,
    required this.searchQuery,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 54,
      padding: const EdgeInsets.only(left: 16, right: 8),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.inputBorder, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(
            Icons.search_rounded,
            color: AppColors.primaryOrange,
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              style: AppTheme.dmSans(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: AppColors.textCharcoal,
              ),
              decoration: InputDecoration(
                hintText: 'Search by name, customer or address...',
                hintStyle: AppTheme.dmSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: AppColors.mutedGray,
                ),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          if (searchQuery.isNotEmpty)
            IconButton(
              icon: const Icon(
                Icons.close_rounded,
                color: AppColors.mutedGray,
                size: 20,
              ),
              onPressed: onClear,
            )
          else
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.softCreamCard,
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                padding: EdgeInsets.zero,
                icon: const Icon(
                  Icons.tune_rounded,
                  color: AppColors.textCharcoal,
                  size: 20,
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Filter options coming soon!'),
                      backgroundColor: AppColors.darkCard,
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _SearchResultsSection extends StatelessWidget {
  final String query;
  final List<RestaurantModel> matchingRestaurants;
  final VoidCallback onClearSearch;

  const _SearchResultsSection({
    required this.query,
    required this.matchingRestaurants,
    required this.onClearSearch,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Search Results',
                    style: AppTheme.dmSans(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textCharcoal,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Matching "$query"',
                    style: AppTheme.dmSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.mutedGray,
                    ),
                  ),
                ],
              ),
            ),
            TextButton.icon(
              onPressed: onClearSearch,
              icon: const Icon(Icons.close_rounded, size: 16, color: AppColors.burntOrange),
              label: Text(
                'Clear',
                style: AppTheme.dmSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.burntOrange,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (matchingRestaurants.isNotEmpty) ...[
          Text(
            'Restaurants & Locations (${matchingRestaurants.length})',
            style: AppTheme.dmSans(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textCharcoal,
            ),
          ),
          const SizedBox(height: 12),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: matchingRestaurants.length,
            separatorBuilder: (_, __) => const SizedBox(height: 14),
            itemBuilder: (context, index) {
              final r = matchingRestaurants[index];
              return GestureDetector(
                onTap: () {
                  final photos = r.photos.isNotEmpty ? r.photos : [r.imagePath];
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BookTableScreen(
                        restaurantId: r.id,
                        restaurant: r.name,
                        subtitle: r.cuisineAndDistance,
                        imageAsset: r.imagePath,
                        photos: photos,
                      ),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.inputBorder),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.asset(
                          r.imagePath,
                          width: 80,
                          height: 80,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 80,
                            height: 80,
                            color: AppColors.softCreamCard,
                            child: const Icon(Icons.restaurant, color: AppColors.burntOrange),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              r.name,
                              style: AppTheme.dmSans(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textCharcoal,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.place_outlined, size: 14, color: AppColors.burntOrange),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    r.address.isNotEmpty ? r.address : r.cuisineAndDistance,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTheme.dmSans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.mutedGray,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                const Icon(Icons.star_rounded, size: 15, color: AppColors.primaryOrange),
                                const SizedBox(width: 3),
                                Text(
                                  '${r.rating}',
                                  style: AppTheme.dmSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textCharcoal,
                                  ),
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  '(${r.reviewCount})',
                                  style: AppTheme.dmSans(
                                    fontSize: 12,
                                    color: AppColors.mutedGray,
                                  ),
                                ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.burntOrange.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    'Book Table',
                                    style: AppTheme.dmSans(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.burntOrange,
                                    ),
                                  ),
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
            },
          ),
          const SizedBox(height: 20),
        ],

        // Search for matching customers in Firestore users collection
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('users').snapshots(),
          builder: (context, userSnapshot) {
            List<Map<String, String>> matchingUsers = [];
            if (userSnapshot.hasData && userSnapshot.data!.docs.isNotEmpty) {
              final q = query.toLowerCase();
              for (final doc in userSnapshot.data!.docs) {
                final data = doc.data() as Map<String, dynamic>;
                final name = data['name'] as String? ?? '';
                final email = data['email'] as String? ?? '';
                final contact = data['contact'] as String? ?? '';
                if (name.toLowerCase().contains(q) ||
                    email.toLowerCase().contains(q) ||
                    contact.toLowerCase().contains(q)) {
                  matchingUsers.add({'name': name, 'email': email, 'contact': contact});
                }
              }
            }

            if (matchingUsers.isEmpty && matchingRestaurants.isEmpty) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.inputBorder),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.search_off_rounded,
                      size: 48,
                      color: AppColors.mutedGray,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No results found for "$query"',
                      style: AppTheme.dmSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textCharcoal,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Try searching by restaurant name, address (e.g. Thamel, Ward 26, Kathmandu), or customer name.',
                      textAlign: TextAlign.center,
                      style: AppTheme.dmSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        color: AppColors.mutedGray,
                      ),
                    ),
                  ],
                ),
              );
            }

            if (matchingUsers.isEmpty) return const SizedBox.shrink();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Matching Customers (${matchingUsers.length})',
                  style: AppTheme.dmSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textCharcoal,
                  ),
                ),
                const SizedBox(height: 10),
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: matchingUsers.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, idx) {
                    final u = matchingUsers[idx];
                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.inputBorder),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: AppColors.burntOrange,
                            child: Text(
                              u['name']!.isNotEmpty ? u['name']![0].toUpperCase() : 'C',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  u['name']!,
                                  style: AppTheme.dmSans(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textCharcoal,
                                  ),
                                ),
                                if (u['email']!.isNotEmpty)
                                  Text(
                                    u['email']!,
                                    style: AppTheme.dmSans(
                                      fontSize: 12,
                                      color: AppColors.mutedGray,
                                    ),
                                  ),
                                if (u['contact']!.isNotEmpty)
                                  Text(
                                    u['contact']!,
                                    style: AppTheme.dmSans(
                                      fontSize: 12,
                                      color: AppColors.mutedGray,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _AiBannerCard extends StatelessWidget {
  final String userName;

  const _AiBannerCard({this.userName = 'Guest'});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AiRecommendationScreen(userName: userName),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.darkCard,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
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
              child: const Icon(
                Icons.auto_awesome,
                color: AppColors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'BOO-KAA AI',
                    style: AppTheme.dmSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryOrange,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Tell us your budget.\nWe\'ll find your place.',
                    style: AppTheme.dmSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.white,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Try smart recommendations',
                    style: AppTheme.dmSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF9E988E),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.white,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}

class _MoodSection extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  const _MoodSection({
    required this.selectedIndex,
    required this.onSelect,
  });

  static const List<Map<String, dynamic>> _moods = [
    {
      'label': 'Cafes',
      'categoryName': 'Cafes',
      'color': AppColors.moodPeach,
      'icon': Icons.coffee_outlined,
    },
    {
      'label': 'Family\nDining',
      'categoryName': 'Family Dining',
      'color': AppColors.moodSage,
      'icon': Icons.roofing_outlined,
    },
    {
      'label': 'Fine\nDining',
      'categoryName': 'Fine Dining',
      'color': AppColors.moodTaupe,
      'icon': Icons.auto_awesome_outlined,
    },
    {
      'label': 'Fast\nFood',
      'categoryName': 'Fast Food',
      'color': AppColors.moodButter,
      'icon': Icons.ramen_dining_outlined,
    },
    {
      'label': 'Celebrations',
      'categoryName': 'Celebrations',
      'color': AppColors.moodBlush,
      'icon': Icons.cake_outlined,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'What\'s the mood?',
          style: AppTheme.dmSans(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textCharcoal,
          ),
        ),
        const SizedBox(height: 14),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: List.generate(_moods.length, (index) {
              final mood = _moods[index];
              final isSelected = selectedIndex == index;

              return Padding(
                padding: const EdgeInsets.only(right: 14),
                child: GestureDetector(
                  onTap: () => onSelect(index),
                  child: Column(
                    children: [
                      Container(
                        width: 76,
                        height: 76,
                        decoration: BoxDecoration(
                          color: mood['color'] as Color,
                          borderRadius: BorderRadius.circular(20),
                          border: isSelected
                              ? Border.all(
                                  color: AppColors.primaryOrange,
                                  width: 2.5,
                                )
                              : null,
                        ),
                        child: Icon(
                          mood['icon'] as IconData,
                          size: 32,
                          color: AppColors.textCharcoal,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: 76,
                        child: Text(
                          mood['label'] as String,
                          style: AppTheme.dmSans(
                            fontSize: 12,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: AppColors.textCharcoal,
                            height: 1.15,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}

class _AvailableNearYouSection extends StatelessWidget {
  final List<RestaurantModel> restaurants;
  final String selectedCategoryName;
  final ValueChanged<int> onFavoriteToggle;

  const _AvailableNearYouSection({
    required this.restaurants,
    required this.selectedCategoryName,
    required this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Available near you ($selectedCategoryName)',
              style: AppTheme.dmSans(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textCharcoal,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (restaurants.isEmpty) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.inputBorder),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.restaurant_outlined,
                  size: 36,
                  color: AppColors.mutedGray,
                ),
                const SizedBox(height: 8),
                Text(
                  'No restaurants under "$selectedCategoryName" yet.',
                  style: AppTheme.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textCharcoal,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ] else ...[
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: List.generate(restaurants.length, (index) {
                final restaurant = restaurants[index];
                return Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: _RestaurantCard(
                    restaurant: restaurant,
                    onFavoritePressed: () => onFavoriteToggle(index),
                  ),
                );
              }),
            ),
          ),
        ],
      ],
    );
  }
}

class _RestaurantCard extends StatelessWidget {
  final RestaurantModel restaurant;
  final VoidCallback onFavoritePressed;

  const _RestaurantCard({
    required this.restaurant,
    required this.onFavoritePressed,
  });

  Widget _buildImage(String imgPath) {
    if (imgPath.startsWith('http://') || imgPath.startsWith('https://')) {
      return Image.network(
        imgPath,
        width: 240,
        height: 170,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _imageError(),
      );
    }
    final file = File(imgPath);
    if (file.existsSync()) {
      return Image.file(
        file,
        width: 240,
        height: 170,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _imageError(),
      );
    }
    return Image.asset(
      imgPath,
      width: 240,
      height: 170,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _imageError(),
    );
  }

  Widget _imageError() {
    return Container(
      width: 240,
      height: 170,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF3A342D),
            AppColors.darkCard,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.restaurant_rounded,
              size: 42,
              color: AppColors.primaryOrange,
            ),
            const SizedBox(height: 6),
            Text(
              restaurant.name,
              style: AppTheme.dmSans(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        final photos = restaurant.photos.isNotEmpty ? restaurant.photos : [restaurant.imagePath];
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BookTableScreen(
              restaurantId: restaurant.id,
              restaurant: restaurant.name,
              subtitle: restaurant.cuisineAndDistance,
              imageAsset: restaurant.imagePath,
              photos: photos,
            ),
          ),
        );
      },
      child: SizedBox(
        width: 240,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 170,
              width: 240,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                color: AppColors.softCreamCard,
              ),
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: _buildImage(restaurant.imagePath),
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: GestureDetector(
                      onTap: onFavoritePressed,
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: const BoxDecoration(
                          color: AppColors.white,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          restaurant.isFavorite
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: restaurant.isFavorite
                              ? const Color(0xFFE53935)
                              : AppColors.textCharcoal,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.white.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: AppColors.availabilityGreen,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            restaurant.availabilityText,
                            style: AppTheme.dmSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textCharcoal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              restaurant.name,
              style: AppTheme.dmSans(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textCharcoal,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              restaurant.cuisineAndDistance,
              style: AppTheme.dmSans(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: AppColors.mutedGray,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(
                  Icons.star_rounded,
                  color: AppColors.primaryOrange,
                  size: 18,
                ),
                const SizedBox(width: 4),
                Text(
                  '${restaurant.rating}',
                  style: AppTheme.dmSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textCharcoal,
                  ),
                ),
                const SizedBox(width: 3),
                Text(
                  '(${restaurant.reviewCount}+)',
                  style: AppTheme.dmSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: AppColors.mutedGray,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
