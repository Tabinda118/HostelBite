import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hostel_bite/utils/app_colors.dart';
import 'package:hostel_bite/screens/customer/my_orders_screen.dart';
import 'package:hostel_bite/screens/profile/profile_settings_screen.dart';
import 'package:hostel_bite/screens/customer/chef_details_screen.dart';
import 'package:hostel_bite/screens/customer/meal_details_screen.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/menu_bloc/menu_bloc.dart';
import '../../blocs/menu_bloc/menu_event.dart';
import '../../blocs/menu_bloc/menu_state.dart';
import '../../models/menu_item_model.dart';

import '../../blocs/favorite_bloc/favorite_bloc.dart';
import '../../blocs/favorite_bloc/favorite_event.dart';
import '../../blocs/favorite_bloc/favorite_state.dart';


import 'package:hostel_bite/blocs/cart_bloc/cart_bloc.dart';
import 'package:hostel_bite/blocs/cart_bloc/cart_event.dart';
import '../../widgets/meal_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:hostel_bite/screens/customer/cart_screen.dart';
import 'package:hostel_bite/screens/customer/notifications_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';


class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({
    super.key,
    this.showFavoritesInitially = false,
  });

  final bool showFavoritesInitially;

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {

  final TextEditingController _searchController = TextEditingController();
  late bool _showFavorites;
  String _selectedCategory = 'All';
  String _sortOption = 'Recommended';
  bool _showAllMeals = false;

  Set<String> availableChefIds = {};

  String? _profileImagePath;
  String _selectedAvatar = 'default';

  String _customerName = '';

  String get _greeting {
    final hour = DateTime.now().hour;

    if (hour < 12) {
      return 'Good Morning';
    } else if (hour < 17) {
      return 'Good Afternoon';
    } else {
      return 'Good Evening';
    }
  }


  void _searchMeals(String value) {
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _showFavorites = widget.showFavoritesInitially;

    context.read<MenuBloc>().add(LoadMenuItems());
    loadAvailableChefs();
    context.read<FavoriteBloc>().add(LoadFavorites('customer_demo'));
    _loadProfileImage();
    _loadCustomerName();

  }


  Future<void> loadAvailableChefs() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('public_chefs')
          .where('isAvailable', isEqualTo: true)
          .get();

      if (!mounted) return;

      setState(() {
        availableChefIds = snapshot.docs.map((doc) => doc.id).toSet();
      });
    } catch (e) {
      debugPrint('Failed to load available chefs: $e');
    }
  }


  Future<void> _loadProfileImage() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      _profileImagePath = prefs.getString('profileImagePath');
      _selectedAvatar = prefs.getString('selectedAvatar') ?? 'default';
    });
  }

  Future<void> _loadCustomerName() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    if (!mounted) return;

    setState(() {
      _customerName = doc.data()?['name'] ?? 'Customer';
    });
  }




  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        top: true,
        bottom: true,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 35, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$_greeting, $_customerName! 👋',
                            style: GoogleFonts.poppins(
                              fontSize: 19,
                              fontWeight: FontWeight.w600,
                              color: AppColors.brown,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Text(
                                'Delivering to',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: AppColors.grey,
                                ),
                              ),
                              const SizedBox(width: 8),
                              InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () {
                                  showModalBottomSheet(
                                    context: context,
                                    backgroundColor: AppColors.white,
                                    shape: const RoundedRectangleBorder(
                                      borderRadius: BorderRadius.vertical(
                                        top: Radius.circular(20),
                                      ),
                                    ),
                                    builder: (context) {
                                      return SafeArea(
                                        top: false,
                                        child: ListTile(
                                          contentPadding: const EdgeInsets.all(20),
                                          leading: const Icon(
                                            Icons.location_on,
                                            color: AppColors.orange,
                                          ),
                                          title: const Text('Lahore'),
                                          subtitle: const Text('Your delivery location'),
                                          trailing: const Icon(
                                            Icons.check_circle,
                                            color: AppColors.orange,
                                          ),
                                          onTap: () => Navigator.pop(context),
                                        ),
                                      );
                                    },
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.peach,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.location_on,
                                        size: 12,
                                        color: AppColors.orange,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Lahore',
                                        style: GoogleFonts.poppins(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.orange,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(
                                        Icons.keyboard_arrow_down,
                                        size: 15,
                                        color: AppColors.orange,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const NotificationsScreen(),
                              ),
                            );
                          },
                          icon: const Icon(
                            Icons.notifications,
                            color: Colors.yellow,
                            size: 25,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ProfileSettingsScreen(
                                  onFavoritesTap: () {
                                    Navigator.pop(context);
                                    setState(() {
                                      _showFavorites = true;
                                      _selectedCategory = 'All';
                                    });
                                  },
                                ),
                              ),
                            ).then((_) {
                              _loadProfileImage();
                            });
                          },
                          child: CircleAvatar(
                            radius: 20,
                            backgroundColor: Colors.grey.shade200,
                            backgroundImage: _profileImagePath != null &&
                                File(_profileImagePath!).existsSync()
                                ? FileImage(File(_profileImagePath!))
                                : null,
                            child: _profileImagePath != null &&
                                File(_profileImagePath!).existsSync()
                                ? null
                                : Icon(
                              _selectedAvatar == 'male'
                                  ? Icons.person
                                  : _selectedAvatar == 'female'
                                  ? Icons.person
                                  : Icons.person_outline,
                              color: _selectedAvatar == 'male'
                                  ? Colors.blue
                                  : _selectedAvatar == 'female'
                                  ? Colors.pink
                                  : Colors.grey,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _buildSearchBar(),
                const SizedBox(height: 22),
                _buildCategories(),
                const SizedBox(height: 22),
                _buildFeaturedChefs(),
                const SizedBox(height: 22),
                _buildPopularMeals(),

              ],
            ),
          ),
        ),
      ),
      //Bottom naviagtion bar
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: BottomNavigationBar(
              currentIndex: _showFavorites ? 1 : 0,
              type: BottomNavigationBarType.fixed,
              backgroundColor: AppColors.white,
              selectedItemColor: AppColors.orange,
              unselectedItemColor: AppColors.grey,
              selectedLabelStyle: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
              unselectedLabelStyle: GoogleFonts.poppins(fontSize: 11),
              onTap: (index) {
                if (index == 0 || index == 1) {
                  setState(() {
                    _showFavorites = index == 1;
                  });
                } else if (index == 2) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const MyOrdersScreen(),
                    ),
                  );
                } else if (index == 3) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ProfileSettingsScreen(
                        onFavoritesTap: () {
                          Navigator.pop(context);
                          setState(() {
                            _showFavorites = true;
                            _selectedCategory = 'All';
                          });
                        },
                      ),
                    ),
                  );
                }
              },
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.home_outlined),
                  activeIcon: Icon(Icons.home),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.favorite_border),
                  activeIcon: Icon(Icons.favorite),
                  label: 'Favorites',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.receipt_long_outlined),
                  label: 'Orders',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.person_outline),
                  activeIcon: Icon(Icons.person),
                  label: 'Profile',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      height: 52,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(Icons.search, color: AppColors.grey),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: _searchMeals,
              decoration: InputDecoration(
                hintText: 'Search homemade meals...',
                hintStyle: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppColors.grey,
                ),
                border: InputBorder.none,
              ),
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.brown,
              ),
            ),
          ),
          if (_searchController.text.isNotEmpty)
            IconButton(
              onPressed: () {
                _searchController.clear();
                setState(() {});
              },
              icon: const Icon(
                Icons.close,
                color: AppColors.grey,
                size: 20,
              ),
            ),
          IconButton(
            onPressed: () {
              showModalBottomSheet(
                context: context,
                backgroundColor: AppColors.white,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                ),
                builder: (context) {
                  return SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Sort Meals',
                            style: GoogleFonts.poppins(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              color: AppColors.brown,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ...[
                            'Recommended',
                            'Price: Low to High',
                            'Price: High to Low',
                          ].map((option) {
                            return RadioListTile<String>(
                              title: Text(
                                option,
                                style: GoogleFonts.poppins(fontSize: 13),
                              ),
                              value: option,
                              groupValue: _sortOption,
                              activeColor: AppColors.orange,
                              onChanged: (value) {
                                setState(() {
                                  _sortOption = value!;
                                });
                                Navigator.pop(context);
                              },
                            );
                          }),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
            icon: const Icon(
              Icons.filter_list,
              color: AppColors.brown,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategories() {
    final categories = [
      ['🍽', 'All'],
      ['🍛', 'Desi'],
      ['🥡', 'Chinese'],
      ['🍔', 'Fast Food'],
      ['🥗', 'Healthy'],
      ['🥖', 'Bakery'],
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Categories',
          style: GoogleFonts.poppins(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: AppColors.brown,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 95,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index][1];
              final isSelected = _selectedCategory == category;

              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedCategory = category;
                  });
                },
                child: Container(
                  width: 75,
                  margin: const EdgeInsets.only(right: 10),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.orange
                        : AppColors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        categories[index][0],
                        style: const TextStyle(fontSize: 27),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        category,
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? AppColors.white
                              : AppColors.brown,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFeaturedChefs() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Featured Home Chefs',
              style: GoogleFonts.poppins(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: AppColors.brown,
              ),
            ),
            Text(
              'See All',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.orange,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 170,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _buildChefCard(
                "Ayesha's Kitchen",
                'Desi · Home Cooked',
                'ayesha.png',
                'ayesha_kitchen.png',
                '4.9',
                'Model Town',
                'hKRYLbcjgyX5YcylMchiAnnYkJ43',
              ),

              _buildChefCard(
                "Bilal's Tiffin",
                'Desi · Daily Tiffin',
                'bilal.jpg',
                'bilal_kitchen.jpg',
                '4.7',
                'Johar Town',
                'gS6rDeMV1WOX7EV0vDPIa86F4dY2',
              ),
              _buildChefCard(
                "Fatima's Tiffin",
                'Desi · Biryani',
                'fatima.jpg',
                'fatima_kitchen.jpg',
                '4.9',
                'Township',
                's5Dtr4uD1eU2hu66Hdym98PomOB3',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildChefCard(
      String name,
      String specialty,
      String image,
      String coverImage,
      String rating,
      String location,
      String chefId,
      ) {
    return InkWell(
      onTap: () {
        final actualChefName = name == "Ayesha's Kitchen"
            ? 'Ayesha'
            : name == "Bilal's Tiffin"
            ? 'Bilal Khan'
            : name == "Fatima's Tiffin"
            ? 'Fatima'
            : name;

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChefDetailsScreen(
              chefName: actualChefName,
              specialty: specialty,
              image: image,
              coverImage: coverImage,
              rating: rating,
              chefId: chefId,
            ),
          ),
        );
      },
    child:  Container(
      width: 155,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              GestureDetector(
                onTap: null,
                child: Padding(
                  padding: EdgeInsets.only(
                    top: name == "Ayesha's Kitchen" ? 8 : 0,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset(
                      'assets/images/$image',
                      height: 85,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      alignment: name == "Ayesha's Kitchen"
                          ? const Alignment(0, -0.5)
                          : Alignment.center,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 12,
                left: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.green,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Open',
                    style: GoogleFonts.poppins(
                      fontSize: 9,
                      color: AppColors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            name,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.brown,
            ),
          ),
          Text(
            specialty,
            style: GoogleFonts.poppins(
              fontSize: 10,
              color: AppColors.grey,
            ),
          ),
          Row(
            children: [
              Text('⭐ $rating', style: GoogleFonts.poppins(fontSize: 9)),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  '📍 $location',
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 9,
                    color: AppColors.grey,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
    );
  }


  Widget _buildPopularMeals() {
    return BlocBuilder<FavoriteBloc, FavoriteState>(
      builder: (context, favoriteState) {
        final favoriteMealIds = favoriteState is FavoriteLoaded
            ? favoriteState.favorites
            .map((favorite) => favorite['mealId'] as String)
            .toSet()
            : <String>{};

        return BlocBuilder<MenuBloc, MenuState>(
          builder: (context, state) {
            if (state is MenuLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is MenuError) {
              return Center(child: Text(state.message));
            }

            if (state is MenuLoaded) {
              final meals = state.menuItems.where((meal) {
                return meal.isAvailable &&
                    availableChefIds.contains(meal.chefId);
              }).toList();

              final filteredMeals = meals.where((meal) {
                final matchesSearch = meal.name.toLowerCase().contains(
                  _searchController.text.toLowerCase(),
                );

                final matchesFavorite = !_showFavorites ||
                    favoriteMealIds.contains(meal.id);

                final matchesCategory = _selectedCategory == 'All' ||
                    meal.category == _selectedCategory;

                return matchesSearch &&
                    matchesFavorite &&
                    matchesCategory;
              }).toList();

              if (_sortOption == 'Price: Low to High') {
                filteredMeals.sort((a, b) => a.price.compareTo(b.price));
              } else if (_sortOption == 'Price: High to Low') {
                filteredMeals.sort((a, b) => b.price.compareTo(a.price));
              }

              return _buildMealsContent(filteredMeals);
            }

            return const SizedBox.shrink();
          },
        );
      },
    );
  }


  Widget _buildMealsContent(List<MenuItemModel> filteredMeals) {
    final displayedMeals = _showAllMeals
        ? filteredMeals
        : filteredMeals.take(4).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Popular Meals heading and See All
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Popular Meals',
              style: GoogleFonts.poppins(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: AppColors.brown,
              ),
            ),
            GestureDetector(
              onTap: () {
                setState(() {
                  _showAllMeals = !_showAllMeals;
                });
              },
              child: Text(
                _showAllMeals ? 'See less ↑' : 'See all →',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: AppColors.orange,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        if (filteredMeals.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                _showFavorites
                    ? 'No favorite meals yet!'
                    : 'No meals found!',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: AppColors.grey,
                ),
              ),
            ),
          )
        else
          GridView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.78,
            ),
            children: displayedMeals.map((meal) {
              return _buildMealCard(meal);
            }).toList(),
          ),
      ],
    );
  }


  Widget _buildMealCard(MenuItemModel meal) {
    final currentUser = FirebaseAuth.instance.currentUser;
    final customerId = currentUser?.uid ?? '';
    final name = meal.name;
    final chef = meal.chefName;
    final price = 'PKR ${meal.price.toStringAsFixed(0)}';
    final image = meal.imageUrl;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => MealDetailsScreen(
                        meal: meal,
                      ),
                    ),
                  );
                },
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(15),
                  ),
                  child: MealImage(
                    imagePath: image,
                    width: double.infinity,
                    height: 100,
                  ),
                ),
              ),
              Positioned(
                top: 7,
                right: 7,
                child: BlocBuilder<FavoriteBloc, FavoriteState>(
                  builder: (context, state) {
                    final isFavorite = state is FavoriteLoaded &&
                        state.favorites.any(
                              (favorite) => favorite['mealId'] == meal.id,
                        );

                    return GestureDetector(
                      onTap: () {
                        if (customerId.isEmpty) return;

                        if (isFavorite) {
                          context.read<FavoriteBloc>().add(
                            RemoveFavorite(customerId, meal.id),
                          );
                        } else {
                          context.read<FavoriteBloc>().add(
                            AddFavorites(customerId, meal.id),
                          );
                        }
                      },
                      child: CircleAvatar(
                        radius: 16,
                        backgroundColor: AppColors.white,
                        child: Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: isFavorite ? Colors.orange : AppColors.grey,
                          size: 19,
                        ),
                      ),
                    );
                  },
                ),
              ),


            ],
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.brown,
                  ),
                ),
                Text(
                  'by $chef',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: AppColors.grey,
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      price,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.orange,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        context.read<CartBloc>().add(AddToCart(
                          meal: meal,
                          portion: 'Full',
                          selectedPrice: meal.fullPrice.round(),
                          instructions: '',
                          quantity: 1,
                        ));
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const CartScreen(),
                          ),
                        );
                      },
                      child: CircleAvatar(
                        radius: 17,
                        backgroundColor: AppColors.orange,
                        child: const Icon(
                          Icons.add,
                          color: AppColors.white,
                          size: 22,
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
    );
  }
}
