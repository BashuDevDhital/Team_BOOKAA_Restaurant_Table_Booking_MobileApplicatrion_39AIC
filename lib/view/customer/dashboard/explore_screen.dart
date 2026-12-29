import 'dart:async';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:boo_kaa/view/customer/profile/book_table_screen.dart';
import '../../widgets/shimmer_loading.dart';

const String currency = 'Rs. ';

class _C {
  static const ink = Color(0xFF1B1B1F);
  static const muted = Color(0xFF6B6B76);
  static const accent = Color(0xFFC2410C);
  static const border = Color(0xFFE9E3D8);
  static const open = Color(0xFF2F6B4F);
  static const badge = Color(0xFFFFF1E0);
}

class MenuItem {
  final String name;
  final String description;
  final double price;
  final String imageAsset;

  const MenuItem(this.name, this.description, this.price, this.imageAsset);
}

class MenuSection {
  final String title;
  final List<MenuItem> items;

  const MenuSection(this.title, this.items);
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
      return ['assets/images/img_5.png'];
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

    final name = map['name'] as String? ?? 'Thapa Restaurant';
    final cuisine = map['cuisine'] as String? ?? 'NEPALI · AUTHENTIC CUISINE';
    final address = map['address'] as String? ?? 'Thamel Marg, Ward 26, Kathmandu';
    final tagline = map['tagline'] as String? ?? 'Authentic Nepali & Continental Flavours';
    final description = map['description'] as String? ??
        'Experience authentic Nepali hospitality, traditional Thakali thali, and delicious continental dishes in Kathmandu.';
    final speciality = map['speciality'] as String? ?? 'Traditional Thakali Thali & Momo Specials';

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
      specials: const [
        MenuItem('Special Thakali Thali Set', 'Local rice, mutton curry, lentil, ghee, pickles', 650.0, 'assets/images/img_12.png'),
        MenuItem('Steamed Chicken Momo', 'Handmade dumplings with spicy tomato chutney', 250.0, 'assets/images/img_14.png'),
        MenuItem('Nepali Masala Chiya', 'Spiced milk tea made fresh', 80.0, 'assets/images/img_18.png'),
      ],
      menu: const [
        MenuSection('Starters', [
          MenuItem('Steamed Chicken Momo', 'Handmade dumplings with spicy tomato chutney', 250.0, 'assets/images/img_14.png'),
          MenuItem('Choila & Bara Set', 'Spiced grilled meat with traditional Newari bara', 350.0, 'assets/images/img_9.png'),
        ]),
        MenuSection('Mains', [
          MenuItem('Special Thakali Thali Set', 'Local rice, mutton curry, lentil, ghee, pickles', 650.0, 'assets/images/img_12.png'),
          MenuItem('Chicken Sekuwa Platter', 'Charcoal grilled marinated chicken skewers', 450.0, 'assets/images/img_19.png'),
        ]),
        MenuSection('Desserts & Drinks', [
          MenuItem('Nepali Masala Chiya', 'Spiced milk tea made fresh', 80.0, 'assets/images/img_18.png'),
          MenuItem('Juju Dhau', 'King curd from Bhaktapur', 150.0, 'assets/images/img_21.png'),
        ]),
      ],
    );
  }
}

const List<Restaurant> defaultRestaurants = [
  Restaurant(
    id: 'thapa_rest_01',
    name: 'Thapa Restaurant',
    tag: 'NEPALI · AUTHENTIC CUISINE',
    cuisine: 'Nepali',
    area: 'Thamel, Kathmandu',
    address: 'Thamel Marg, Ward 26, Kathmandu',
    hours: 'Open today · 10:00 AM – 10:00 PM',
    tagline: 'Authentic Nepali & Continental Flavours',
    speciality: 'Traditional Thakali Thali & Momo Specials',
    description:
        'Experience authentic Nepali hospitality, traditional Thakali thali, and delicious continental dishes in Kathmandu.',
    tint: Color(0xFFC2410C),
    images: [
      'assets/images/img_5.png',
      'assets/images/img.png',
      'assets/images/img_2.png',
    ],
    specials: [
      MenuItem('Special Thakali Thali Set', 'Local rice, mutton curry, lentil, ghee, pickles', 650.0, 'assets/images/img_12.png'),
      MenuItem('Steamed Chicken Momo', 'Handmade dumplings with spicy tomato chutney', 250.0, 'assets/images/img_14.png'),
      MenuItem('Nepali Masala Chiya', 'Spiced milk tea made fresh', 80.0, 'assets/images/img_18.png'),
    ],
    menu: [
      MenuSection('Starters', [
        MenuItem('Steamed Chicken Momo', 'Handmade dumplings with spicy tomato chutney', 250.0, 'assets/images/img_14.png'),
        MenuItem('Choila & Bara Set', 'Spiced grilled meat with traditional Newari bara', 350.0, 'assets/images/img_9.png'),
      ]),
      MenuSection('Mains', [
        MenuItem('Special Thakali Thali Set', 'Local rice, mutton curry, lentil, ghee, pickles', 650.0, 'assets/images/img_12.png'),
        MenuItem('Chicken Sekuwa Platter', 'Charcoal grilled marinated chicken skewers', 450.0, 'assets/images/img_19.png'),
      ]),
      MenuSection('Desserts & Drinks', [
        MenuItem('Nepali Masala Chiya', 'Spiced milk tea made fresh', 80.0, 'assets/images/img_18.png'),
        MenuItem('Juju Dhau', 'King curd from Bhaktapur', 150.0, 'assets/images/img_21.png'),
      ]),
    ],
  ),
];

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final PageController _heroController = PageController();
  final ScrollController _scroll = ScrollController();
  int _restaurantIndex = 0;
  int _photoIndex = 0;

  Timer? _autoSlideTimer;

  @override
  void initState() {
    super.initState();
    _startAutoSlide();
  }

  void _startAutoSlide() {
    _autoSlideTimer?.cancel();
    _autoSlideTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (!_heroController.hasClients) return;
      if (_scroll.hasClients && _scroll.offset > 120) return;
    });
  }

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    _scroll.dispose();
    _heroController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('restaurants').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: ShimmerCardLoading(imageHeight: 220, padding: EdgeInsets.zero),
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
                          _photoIndex = 0;
                        });
                        if (_heroController.hasClients) {
                          _heroController.jumpToPage(0);
                        }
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
                controller: _scroll,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _hero(photos, currentRestaurant.tint),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        child: KeyedSubtree(
                          key: ValueKey('${currentRestaurant.id}_$_photoIndex'),
                          child: _details(context, currentRestaurant),
                        ),
                      ),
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

  Widget _hero(List<String> photos, Color tint) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      child: SizedBox(
        height: 260,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            PageView.builder(
              controller: _heroController,
              itemCount: photos.length,
              onPageChanged: (i) => setState(() => _photoIndex = i),
              itemBuilder: (_, i) => _slideImage(photos[i], tint),
            ),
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
                      'Swipe for more',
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
                  '${_photoIndex + 1} / ${photos.length}',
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
                      width: i == _photoIndex ? 22 : 8,
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        color: i == _photoIndex ? Colors.white : Colors.white54,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _slideImage(String imgPath, Color tint) {
    if (imgPath.startsWith('http://') || imgPath.startsWith('https://')) {
      return Image.network(
        imgPath,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stackTrace) => _fallbackGradient(tint),
      );
    }
    final file = File(imgPath);
    if (file.existsSync()) {
      return Image.file(
        file,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stackTrace) => _fallbackGradient(tint),
      );
    }
    if (imgPath.startsWith('assets/')) {
      return Image.asset(
        imgPath,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stackTrace) => _fallbackGradient(tint),
      );
    }
    return _fallbackGradient(tint);
  }

  Widget _fallbackGradient(Color tint) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [tint, Colors.black87],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Center(
        child: Icon(Icons.restaurant, size: 48, color: Colors.white70),
      ),
    );
  }

  Widget _chip(Widget child) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(99),
        ),
        child: child,
      );

  Widget _details(BuildContext context, Restaurant r) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          r.tag.toUpperCase(),
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
            color: _C.accent,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          r.name,
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            color: _C.ink,
          ),
        ),
        const SizedBox(height: 14),
        _infoRow(Icons.place_outlined, r.address, _C.muted),
        const SizedBox(height: 8),
        _infoRow(Icons.schedule, r.hours, _C.open),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 16),
          child: Divider(height: 1, color: _C.border),
        ),
        if (r.tagline.isNotEmpty) ...[
          Text(
            r.tagline,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: _C.ink,
            ),
          ),
          const SizedBox(height: 8),
        ],
        if (r.description.isNotEmpty) ...[
          Text(
            r.description,
            style: const TextStyle(fontSize: 14, height: 1.5, color: _C.muted),
          ),
          const SizedBox(height: 24),
        ],
        const Text(
          "Chef's specials",
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: _C.ink,
          ),
        ),
        const SizedBox(height: 10),
        if (r.speciality.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: _C.badge,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.star_rounded, size: 18, color: _C.accent),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'Speciality: ${r.speciality}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _C.accent,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        SizedBox(
          height: 170,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: r.specials.length,
            separatorBuilder: (context, index) => const SizedBox(width: 12),
            itemBuilder: (_, i) => _SpecialCard(item: r.specials[i]),
          ),
        ),
        const SizedBox(height: 20),
        _MenuList(restaurant: r),
        const SizedBox(height: 14),
        const Text(
          'Choose your date, time and party size next.',
          style: TextStyle(fontSize: 12, color: _C.muted),
        ),
      ],
    );
  }

  Widget _infoRow(IconData icon, String text, Color color) => Row(
        children: [
          Icon(icon, size: 18, color: _C.muted),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: TextStyle(fontSize: 14, color: color)),
          ),
        ],
      );
}

class _SpecialCard extends StatelessWidget {
  final MenuItem item;

  const _SpecialCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 150,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _C.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FoodImage(item: item, size: 85, width: double.infinity),
          const Spacer(),
          Text(
            item.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: _C.ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '$currency${item.price.toStringAsFixed(2)}',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: _C.accent,
            ),
          ),
        ],
      ),
    );
  }
}

class _FoodImage extends StatelessWidget {
  final MenuItem item;
  final double size;
  final double? width;

  const _FoodImage({required this.item, required this.size, this.width});

  @override
  Widget build(BuildContext context) {
    final imgPath = item.imageAsset;
    Widget child;

    if (imgPath.startsWith('http://') || imgPath.startsWith('https://')) {
      child = Image.network(
        imgPath,
        height: size,
        width: width ?? size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _errorPlaceholder(),
      );
    } else {
      final file = File(imgPath);
      if (file.existsSync()) {
        child = Image.file(
          file,
          height: size,
          width: width ?? size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _errorPlaceholder(),
        );
      } else {
        child = Image.asset(
          imgPath,
          height: size,
          width: width ?? size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _errorPlaceholder(),
        );
      }
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: child,
    );
  }

  Widget _errorPlaceholder() {
    return Container(
      height: size,
      width: width ?? size,
      alignment: Alignment.center,
      color: _C.badge,
      child: Icon(Icons.restaurant, size: size * 0.4, color: _C.accent),
    );
  }
}

class _MenuList extends StatelessWidget {
  final Restaurant restaurant;

  const _MenuList({required this.restaurant});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Explore the menu',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: _C.ink,
          ),
        ),
        for (final section in restaurant.menu) ...[
          const SizedBox(height: 18),
          Text(
            section.title.toUpperCase(),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: _C.accent,
            ),
          ),
          const SizedBox(height: 8),
          for (final item in section.items)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _C.border),
              ),
              child: Row(
                children: [
                  _FoodImage(item: item, size: 64),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.name,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: _C.ink,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            height: 1.3,
                            color: _C.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '$currency${item.price.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: _C.accent,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }
}
