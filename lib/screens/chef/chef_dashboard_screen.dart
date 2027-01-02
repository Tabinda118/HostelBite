import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hostel_bite/models/order_model.dart';
import 'package:hostel_bite/utils/app_colors.dart';
import 'package:hostel_bite/screens/chef/add_edit_meal_screen.dart';
import 'package:hostel_bite/screens/chef/chef_orders_screen.dart';
import 'package:hostel_bite/screens/chef/chef_profile_screen.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/menu_bloc/menu_bloc.dart';
import '../../blocs/menu_bloc/menu_event.dart';
import '../../blocs/menu_bloc/menu_state.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../widgets/meal_image.dart';


import '../../blocs/order_bloc/order_bloc.dart';
import '../../blocs/order_bloc/order_event.dart';
import '../../blocs/order_bloc/order_state.dart';
import 'package:hostel_bite/screens/chef/notifications_screen.dart';



class ChefDashboardScreen extends StatefulWidget {
  const ChefDashboardScreen({super.key});



  @override
  State<ChefDashboardScreen> createState() => _ChefDashboardScreenState();
}

class _ChefDashboardScreenState extends State<ChefDashboardScreen> {

  bool _isAvailable = true;
  String chefName = '';
  String chefLocation = '';
  String chefImage = 'assets/images/ayesha.png';

  @override
  void initState() {
    super.initState();
    loadChefProfile();

    context.read<MenuBloc>().add(LoadMenuItems());
    context.read<OrderBloc>().add(LoadOrders());
  }

  Future<void> toggleAvailability() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final newValue = !_isAvailable;

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .update({
        'isAvailable': newValue,
      });

      await FirebaseFirestore.instance
          .collection('public_chefs')
          .doc(uid)
          .update({
        'isAvailable': newValue,
      });

      if (!mounted) return;

      setState(() {
        _isAvailable = newValue;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newValue ? 'You are now available' : 'You are now unavailable',
          ),
        ),
      );
    } catch (e) {
      debugPrint('Availability update failed: $e');
    }
  }


  Future<void> loadChefProfile() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) return;

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get();

    if (doc.exists && mounted) {
      setState(() {
        chefName = doc.data()?['name'] ?? 'Home Chef';
        debugPrint('Logged in UID: $uid');
        debugPrint('Chef Name: ${doc.data()?['name']}');
        chefLocation = doc.data()?['serviceArea'] ?? 'Location not set';
        _isAvailable = doc.data()?['isAvailable'] ?? true;

        chefImage = chefName.toLowerCase().contains('bilal')
            ? 'assets/images/bilal.jpg'
            : chefName.toLowerCase().contains('fatima')
            ? 'assets/images/fatima.jpg'
            : 'assets/images/ayesha.png';
      });
    }
  }





  // Sample menu items (demo)
  final List<Map<String, dynamic>> _menuItems = [
    {
      'id': 'm1',
      'name': 'Chicken Karahi',
      'category': 'Desi',
      'price': 350,
      'image': 'https://images.unsplash.com/photo-1589302168068-964664d93dc0?w=200',
    },
    {
      'id': 'm2',
      'name': 'Chicken Biryani',
      'category': 'Desi',
      'price': 320,
      'image': 'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?w=200',
    },
  ];

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 16),
              _buildProfileCard(),
              const SizedBox(height: 24),
              _buildStatsSection(),
              const SizedBox(height: 24),
              _buildEarningsSection(),
              const SizedBox(height: 24),
              _buildRecentOrders(),
              const SizedBox(height: 24),
              _buildMyMenu(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${_getGreeting()}, ${chefName.isEmpty ? 'Home Chef' : chefName} 👋',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.brown,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "Here's your kitchen today",
                style: GoogleFonts.poppins(fontSize: 13, color: AppColors.grey),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const NotificationsScreen(),
              ),
            );
          },
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.orange.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: const Icon(
              Icons.notifications_outlined,
              color: AppColors.orange,
              size: 20,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProfileCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.orange.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.white, width: 3),
              boxShadow: [
                BoxShadow(
                  color: AppColors.orange.withOpacity(0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ClipOval(
              child: Image.asset(
                chefImage,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: AppColors.peach,
                  child: const Icon(
                    Icons.person,
                    color: AppColors.orange,
                    size: 28,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
            "${chefName.isEmpty ? 'Home Chef' : chefName}'s Kitchen",
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.brown,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.star, color: AppColors.gold, size: 12),
                    const SizedBox(width: 4),
                    Text(
                      '4.9',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.brown,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                        '· 📍 $chefLocation',
                      style: GoogleFonts.poppins(fontSize: 10, color: AppColors.grey),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: _isAvailable
                            ? AppColors.green.withOpacity(0.12)
                            : AppColors.red.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        _isAvailable ? '✅ Available' : '❌ Unavailable',
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: _isAvailable ? AppColors.green : AppColors.red,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: toggleAvailability,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 44,
                        height: 24,
                        decoration: BoxDecoration(
                          color: _isAvailable ? AppColors.green : AppColors.grey,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Stack(
                          children: [
                            AnimatedPositioned(
                              duration: const Duration(milliseconds: 200),
                              top: 2,
                              left: _isAvailable ? 22 : 2,
                              child: Container(
                                width: 20,
                                height: 20,
                                decoration: const BoxDecoration(
                                  color: AppColors.white,
                                  shape: BoxShape.circle,
                                ),
                              ),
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
        ],
      ),
    );
  }

  Widget _buildStatsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Today at a glance',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.brown,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _buildStatCard('12', 'Meals'),
            const SizedBox(width: 10),
            _buildStatCard('8', 'Orders'),
            const SizedBox(width: 10),
            _buildStatCard('12K', 'PKR Today'),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.orange.withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.orange,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.poppins(fontSize: 10, color: AppColors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEarningsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Earnings Summary',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.brown,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.orange.withOpacity(0.08),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('This Week', style: GoogleFonts.poppins(fontSize: 11, color: AppColors.grey)),
                  Text(
                    'PKR 45,200',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.orange,
                    ),
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Divider(color: AppColors.border, height: 1),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Last Week', style: GoogleFonts.poppins(fontSize: 11, color: AppColors.grey)),
                  Text(
                    'PKR 38,500',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.brown,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
  Widget _buildRecentOrders() {
    return BlocBuilder<OrderBloc, OrderState>(
      builder: (context, state) {
        if (state is OrderLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (state is OrderLoaded) {
          final currentUser = FirebaseAuth.instance.currentUser;

          final recentOrders = state.orders
              .where((order) => order.chefId == currentUser?.uid)
              .toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

          final displayedOrders = recentOrders.take(2).toList();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent Orders',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.brown,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ChefOrdersScreen(),
                        ),
                      );
                    },
                    child: Text(
                      'See all →',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.orange,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              if (displayedOrders.isEmpty)
                const Text('No recent orders yet.')
              else
                ...displayedOrders.map(
                      (order) => _buildOrderCard(order),
                ),
            ],
          );
        }

        if (state is OrderError) {
          return Text('Unable to load orders: ${state.message}');
        }

        return const Center(
          child: CircularProgressIndicator(),
        );
      },
    );
  }


  Widget _buildOrderCard(OrderModel order) {
    final isPending =
        order.status == 'Placed' || order.status == 'Pending';

    final firstItem = order.items.isNotEmpty ? order.items.first : null;

    final mealName = firstItem?['name'] ??
        firstItem?['mealName'] ??
        'Meal';

    final quantity = firstItem?['quantity'] ?? 1;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: isPending
            ? Border.all(color: AppColors.orange, width: 1.5)
            : null,
        boxShadow: [
          BoxShadow(
            color: AppColors.orange.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Order #${order.id.substring(0, order.id.length > 6 ? 6 : order.id.length)}',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.brown,
                  ),
                ),
              ),
              Text(
                order.status,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: isPending
                      ? AppColors.orange
                      : AppColors.green,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Text(
            '$mealName × $quantity',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.grey,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            'PKR ${order.totalAmount.toStringAsFixed(0)}',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.grey,
            ),
          ),

          const SizedBox(height: 12),

          if (isPending)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      _updateDashboardOrderStatus(
                          order.id, 'Cancelled');
                    },
                    child: const Text('Reject'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      _updateDashboardOrderStatus(
                          order.id, 'Accepted');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.orange,
                      foregroundColor: AppColors.white,
                    ),
                    child: const Text('Accept'),
                  ),
                ),
              ],
            )
          else if (order.status == 'Accepted' ||
              order.status == 'Preparing' ||
              order.status == 'Ready')
            SizedBox(
              width: double.infinity,
              height: 36,
              child: ElevatedButton(
                onPressed: () {
                  final nextStatus = order.status == 'Accepted'
                      ? 'Preparing'
                      : order.status == 'Preparing'
                      ? 'Ready'
                      : 'Delivered';

                  _updateDashboardOrderStatus(order.id, nextStatus);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.orange,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  order.status == 'Accepted'
                      ? 'Start Preparing →'
                      : order.status == 'Preparing'
                      ? 'Mark as Ready →'
                      : 'Mark as Delivered →',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }



  void _updateDashboardOrderStatus(
      String orderId, String newStatus) {
    context.read<OrderBloc>().add(
      UpdateOrderStatus(orderId, newStatus),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Order status updated to $newStatus'),
      ),
    );
  }


  Widget _buildMyMenu() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'My Menu',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.brown,
              ),
            ),
            GestureDetector(
              onTap: () {
                Navigator.push(context, MaterialPageRoute(
                  builder: (_) => const AddEditMealScreen(),
                ));
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.orange,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.add, color: AppColors.white, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      'Add Meal',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        BlocBuilder<MenuBloc, MenuState>(
          builder: (context, state) {
            if (state is MenuLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is MenuError) {
              return Text(state.message);
            }

            if (state is MenuLoaded) {
              final savedMeals = state.menuItems
                  .map((meal) => {
                'id': meal.id,
                'chefId': meal.chefId,
                'name': meal.name,
                'category': meal.category,
                'price': meal.price,
                'image': meal.imageUrl,
              })
                  .toList();

              // YAHAN PASTE KARO
              print('Current Chef UID: ${FirebaseAuth.instance.currentUser?.uid}');

              for (final meal in savedMeals) {
                print('${meal['name']} | Chef ID: ${meal['chefId']}');
              }

              final allMeals = savedMeals
                  .where((meal) =>
              meal['chefId'] ==
                  FirebaseAuth.instance.currentUser?.uid)
                  .toList();

              return Column(
                children: allMeals
                    .map((item) => _buildMenuItem(item))
                    .toList(),
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ],
    );
  }


  void _deleteMeal(String mealId) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Meal?'),
        content: const Text(
          'Are you sure you want to delete this meal?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);

              context.read<MenuBloc>().add(
                DeleteMenuItem(mealId),
              );

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Meal deleted!'),
                  backgroundColor: AppColors.green,
                ),
              );
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.red),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(Map<String, dynamic> item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.orange.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: MealImage(
              imagePath: item['image'] ?? '',
              width: 60,
              height: 60,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['name'],
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.brown,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${item['category']} · PKR ${item['price']}',
                  style: GoogleFonts.poppins(fontSize: 11, color: AppColors.grey),
                ),
              ],
            ),
          ),
          Row(
            children: [
              // Edit Button
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddEditMealScreen(mealId: item['id']),
                    ),
                  );
                },
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    color: const Color(0xFFFFE0C2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.edit,
                    color: AppColors.orange,
                    size: 14,
                  ),
                ),
              ),

              const SizedBox(width: 8),

    if (item['id'] != 'm1' && item['id'] != 'm2') ...[
              // Delete Button
              GestureDetector(
                onTap: () => _deleteMeal(item['id']),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    color: AppColors.peach,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.delete_outline,
                    color: AppColors.red,
                    size: 16,
                  ),
                ),
              ),
    ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      margin: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.of(context).padding.bottom,
      ),
      height: 68,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.orange.withOpacity(0.15),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(Icons.home, 'Dashboard', true, () {}),
          _buildNavItem(Icons.receipt_long, 'Orders', false, () {
            Navigator.push(context, MaterialPageRoute(
              builder: (_) => const ChefOrdersScreen(),
            ));
          }),
          _buildNavItem(Icons.add, 'Add Meal', false, () {
            Navigator.push(context, MaterialPageRoute(
              builder: (_) => const AddEditMealScreen(),
            ));
          }),
          _buildNavItem(Icons.person_outline, 'Profile', false, () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ChefProfileScreen(),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, bool isActive, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 40,
            height: 26,
            decoration: BoxDecoration(
              color: isActive ? AppColors.peach : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              icon,
              size: 22,
              color: isActive ? AppColors.orange : AppColors.grey,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 10,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
              color: isActive ? AppColors.orange : AppColors.grey,
            ),
          ),
        ],
      ),
    );
  }
}