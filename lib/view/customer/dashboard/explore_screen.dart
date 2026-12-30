import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:boo_kaa/app_theme.dart';
import '../profile/book_table_screen.dart';

class _C {
  static const ink = Color(0xFF1C1917);
  static const muted = Color(0xFF78716C);
  static const accent = Color(0xFFC2410C);
  static const bg = Color(0xFFFAFAF9);
  static const badge = Color(0xFFFFEDD5);
}

class MenuItem {
  final String title;
  final String description;
  final double price;
  final String imagePath;

  const MenuItem(this.title, this.description, this.price, this.imagePath);
}

class MenuSection {
  final String sectionTitle;
  final List<MenuItem> items;

  const MenuSection(this.sectionTitle, this.items);
}

class Restaurant {
  final String id;
  final String name;
  final String tag;
  final String cuisine;
  final String area;
  final String address;
  final String hours;
  final String tagline;
  final String speciality;
  final String description;
  final List<String> images;
  final Color tint;
  final List<MenuItem> specials;
  final List<MenuSection> menu;

  const Restaurant({
    required this.id,
    required this.name,
    required this.tag,
    required this.cuisine,
    required this.area,
    required this.address,
    required this.hours,
    required this.tagline,
    required this.speciality,
    required this.description,
    required this.images,
    required this.tint,
    required this.specials,
    required this.menu,
  });

  factory Restaurant.fromFirestoreDoc(DocumentSnapshot doc) {
    final map = doc.data() as Map<String, dynamic>? ?? {};

    List<String> parsePhotos(dynamic data) {
      if (data is List) {
        final list = data.map((e) => e.toString()).where((e) => e.isNotEmpty).toList();
        if (list.isNotEmpty) return list;
      }
      final single = map['photoPath'] as String?;
      if (single != null && single.isNotEmpty) {
        return [single];
      }
      return [];
    }

    String formatTime(int h, int m) {
      final period = h >= 12 ? 'PM' : 'AM';
      final hour = h > 12 ? h - 12 : (h == 0 ? 12 : h);
      final min = m.toString().padLeft(2, '0');
      return '$hour:$min $period';
    }

    String parseTimeStr(dynamic opensData, dynamic closesData) {
      String opens = '10:00 AM';
      String closes = '10:00 PM';
      if (opensData is Map) {
        final h = (opensData['hour'] as num?)?.toInt() ?? 10;
        final m = (opensData['minute'] as num?)?.toInt() ?? 0;
        opens = formatTime(h, m);
      }
      if (closesData is Map) {
        final h = (closesData['hour'] as num?)?.toInt() ?? 22;
        final m = (closesData['minute'] as num?)?.toInt() ?? 0;
        closes = formatTime(h, m);
      }
      return 'Open today · $opens – $closes';
    }

    final name = map['name'] as String? ?? 'Restaurant';
    final cuisine = map['cuisine'] as String? ?? 'FINE DINING';
    final address = map['address'] as String? ?? '';
    final tagline = map['tagline'] as String? ?? '';
    final description = map['description'] as String? ?? '';
    final speciality = map['speciality'] as String? ?? '';

    return Restaurant(
      id: doc.id,
      name: name,
      tag: cuisine.toUpperCase(),
      cuisine: cuisine,
      area: address.contains(',') ? address.split(',').last.trim() : address,
      address: address,
      hours: parseTimeStr(map['opensAt'], map['closesAt']),
      tagline: tagline,
      speciality: speciality,
      description: description,
      images: parsePhotos(map['photos']),
      tint: const Color(0xFFC2410C),
      specials: const [],
      menu: const [],
    );
  }
}

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  int _restaurantIndex = 0;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('restaurants').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: _C.accent),
          );
        }

        List<Restaurant> list = [];
        if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
          list = snapshot.data!.docs.map((doc) => Restaurant.fromFirestoreDoc(doc)).toList();
        }

        if (list.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(32.0),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.restaurant_rounded, size: 48, color: _C.muted),
                  SizedBox(height: 12),
                  Text(
                    'No Restaurants Available',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _C.ink),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Restaurants registered in the database will appear here.',
                    style: TextStyle(fontSize: 14, color: _C.muted),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        }

        if (_restaurantIndex >= list.length) {
          _restaurantIndex = 0;
        }

        final currentRestaurant = list[_restaurantIndex];
        final photos = currentRestaurant.images.isNotEmpty
            ? currentRestaurant.images
            : ['assets/images/img_5.png'];

        return Column(
          children: [
            if (list.length > 1)
              Container(
                height: 48,
                color: Colors.white,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: list.length,
                  itemBuilder: (context, idx) {
                    final selected = idx == _restaurantIndex;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _restaurantIndex = idx;
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: selected ? _C.accent : _C.badge,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          list[idx].name,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: selected ? Colors.white : _C.accent,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AutoSlidingBanner(
                      key: ValueKey('${currentRestaurant.id}_${photos.join(',')}'),
                      photos: photos,
                      tint: currentRestaurant.tint,
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                      child: _details(context, currentRestaurant),
                    ),
                  ],
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BookTableScreen(
                        restaurantId: currentRestaurant.id,
                        restaurant: currentRestaurant.name,
                        subtitle: '${currentRestaurant.cuisine} · ${currentRestaurant.area}',
                        imageAsset: photos.first,
                        photos: photos,
                      ),
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _C.accent,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  child: const Text('Book a table'),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _details(BuildContext context, Restaurant r) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _C.badge,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                r.tag,
                style: const TextStyle(
                  color: _C.accent,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFDCFCE7),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.circle, size: 6, color: Color(0xFF16A34A)),
                  SizedBox(width: 5),
                  Text(
                    'Tables Available',
                    style: TextStyle(
                      color: Color(0xFF16A34A),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          r.name,
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: _C.ink,
            height: 1.15,
          ),
        ),
        if (r.tagline.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            r.tagline,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: _C.accent,
            ),
          ),
        ],
        const SizedBox(height: 14),

        Row(
          children: [
            const Icon(Icons.location_on_outlined, size: 16, color: _C.muted),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                r.address,
                style: const TextStyle(fontSize: 13, color: _C.muted),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            const Icon(Icons.access_time_rounded, size: 16, color: _C.muted),
            const SizedBox(width: 4),
            Text(
              r.hours,
              style: const TextStyle(fontSize: 13, color: _C.muted),
            ),
          ],
        ),
        const SizedBox(height: 20),

        if (r.description.isNotEmpty) ...[
          const Text(
            'About',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _C.ink),
          ),
          const SizedBox(height: 6),
          Text(
            r.description,
            style: const TextStyle(fontSize: 14, color: _C.muted, height: 1.45),
          ),
          const SizedBox(height: 20),
        ],

        if (r.speciality.isNotEmpty) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE7E5E4)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _C.badge,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.star_rounded, color: _C.accent, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Chef\'s Speciality',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: _C.ink),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        r.speciality,
                        style: const TextStyle(fontSize: 13, color: _C.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
        _chefsSpecialsSection(context, r.id),
      ],
    );
  }

  Widget _chefsSpecialsSection(BuildContext context, String restaurantId) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('restaurants')
          .doc(restaurantId)
          .collection('menu')
          .where('isChefSpecial', isEqualTo: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const SizedBox.shrink();
        }

        final items = snapshot.data!.docs;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Chef\'s Specials',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: _C.ink),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _C.badge,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.auto_awesome, size: 12, color: _C.accent),
                      SizedBox(width: 4),
                      Text(
                        'Must Try',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: _C.accent),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 190,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: items.length,
                separatorBuilder: (context, index) => const SizedBox(width: 14),
                itemBuilder: (context, index) {
                  final data = items[index].data() as Map<String, dynamic>;
                  final name = data['name'] ?? 'Special Dish';
                  final desc = data['description'] ?? '';
                  final price = (data['price'] as num?)?.toDouble() ?? 0.0;
                  final photo = data['photoPath'] ?? '';

                  return Container(
                    width: 150,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE7E5E4)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                          child: SizedBox(
                            height: 100,
                            width: 150,
                            child: _buildItemImage(photo),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: _C.ink),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (desc.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  desc,
                                  style: const TextStyle(fontSize: 11, color: _C.muted),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                              const SizedBox(height: 6),
                              Text(
                                'Rs. ${price.toStringAsFixed(0)}',
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: _C.accent),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
          ],
        );
      },
    );
  }

  Widget _buildItemImage(String path) {
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return Image.network(
        path,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _itemImageFallback(),
      );
    }
    final file = File(path);
    if (file.existsSync()) {
      return Image.file(
        file,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _itemImageFallback(),
      );
    }
    if (path.isNotEmpty) {
      return Image.asset(
        path,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _itemImageFallback(),
      );
    }
    return _itemImageFallback();
  }

  Widget _itemImageFallback() {
    return Container(
      color: const Color(0xFFF5F5F4),
      child: const Center(
        child: Icon(Icons.restaurant_menu_rounded, color: _C.accent, size: 28),
      ),
    );
  }
}

class AutoSlidingBanner extends StatefulWidget {
  final List<String> photos;
  final Color tint;

  const AutoSlidingBanner({
    super.key,
    required this.photos,
    required this.tint,
  });

  @override
  State<AutoSlidingBanner> createState() => _AutoSlidingBannerState();
}

class _AutoSlidingBannerState extends State<AutoSlidingBanner> {
  late final PageController _pageController;
  Timer? _timer;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _startTimer();
  }

  @override
  void didUpdateWidget(covariant AutoSlidingBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.photos.length != widget.photos.length ||
        !listEquals(oldWidget.photos, widget.photos)) {
      _currentIndex = 0;
      if (_pageController.hasClients) {
        _pageController.jumpToPage(0);
      }
      _startTimer();
    }
  }

  void _startTimer() {
    _timer?.cancel();
    if (widget.photos.length <= 1) return;

    _timer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted || !_pageController.hasClients) return;
      final nextPage = (_currentIndex + 1) % widget.photos.length;
      _pageController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final photos = widget.photos;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      child: SizedBox(
        height: 260,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            PageView.builder(
              controller: _pageController,
              itemCount: photos.length,
              onPageChanged: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              itemBuilder: (_, i) => _slideImage(photos[i], widget.tint),
            ),
            if (photos.length > 1) ...[
              Positioned(
                top: 14,
                left: 14,
                child: IgnorePointer(
                  child: _chip(const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.swipe, size: 14, color: Colors.white),
                      SizedBox(width: 6),
                      Text(
                        'Auto-sliding photos',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  )),
                ),
              ),
              Positioned(
                top: 14,
                right: 14,
                child: IgnorePointer(
                  child: _chip(Text(
                    '${_currentIndex + 1} / ${photos.length}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  )),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 14,
                child: IgnorePointer(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      photos.length,
                      (i) => AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: i == _currentIndex ? 22 : 8,
                        height: 8,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          color: i == _currentIndex ? Colors.white : Colors.white54,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _chip(Widget child) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(16),
      ),
      child: child,
    );
  }

  Widget _slideImage(String path, Color tint) {
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return Image.network(
        path,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _fallbackImage(tint),
      );
    }
    final file = File(path);
    if (file.existsSync()) {
      return Image.file(
        file,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _fallbackImage(tint),
      );
    }
    if (path.isNotEmpty) {
      return Image.asset(
        path,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _fallbackImage(tint),
      );
    }
    return _fallbackImage(tint);
  }

  Widget _fallbackImage(Color tint) {
    return Container(
      color: tint,
      child: const Center(
        child: Icon(Icons.restaurant_rounded, size: 64, color: Colors.white54),
      ),
    );
  }
}
