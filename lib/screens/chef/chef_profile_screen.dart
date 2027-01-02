import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hostel_bite/utils/app_colors.dart';
import 'package:hostel_bite/screens/auth/login_screen.dart';
import 'package:hostel_bite/screens/chef/chef_dashboard_screen.dart';
import 'package:hostel_bite/screens/chef/chef_orders_screen.dart';
import 'package:hostel_bite/screens/chef/add_edit_meal_screen.dart';

import 'package:hostel_bite/repositories/auth_repository.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hostel_bite/screens/chef/notifications_screen.dart';

class ChefProfileScreen extends StatefulWidget {
  const ChefProfileScreen({super.key});

  @override
  State<ChefProfileScreen> createState() => _ChefProfileScreenState();
}

class _ChefProfileScreenState extends State<ChefProfileScreen> {
  bool _isAvailable = true;

  String _chefName = '';
  String _chefEmail = '';
  String _chefPhone = '';
  String _serviceArea = '';
  bool _isLoading = true;

  final TextEditingController _nameController =
  TextEditingController();

  final TextEditingController _phoneController =
  TextEditingController();

  final TextEditingController _areaController =
  TextEditingController();



  @override
  void initState() {
    super.initState();
    _loadChefProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _areaController.dispose();
    super.dispose();
  }

  Future<void> _loadChefProfile() async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) return;

      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (!doc.exists) return;

      final data = doc.data()!;

      if (!mounted) return;

      setState(() {
        _chefName = data['name'] ?? 'Chef';
        _chefEmail = data['email'] ?? '';
        _chefPhone = data['phone'] ?? '';
        _serviceArea = data['serviceArea'] ?? '';
        _isAvailable = data['isAvailable'] ?? true;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Chef profile error: $e');

      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showEditProfileDialog() {
    _nameController.text = _chefName;
    _phoneController.text = _chefPhone;
    _areaController.text = _serviceArea;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        title: Text(
          'Edit Chef Profile',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: AppColors.brown,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildEditField('Full Name', _nameController),
              const SizedBox(height: 12),
              _buildEditField('Phone Number', _phoneController),
              const SizedBox(height: 12),
              _buildEditField('Service Area', _areaController),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: _saveChefProfile,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.orange,
            ),
            child: const Text(
              'Save Changes',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveChefProfile() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Name cannot be empty')),
      );
      return;
    }

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .update({
        'name': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'serviceArea': _areaController.text.trim(),
      });

      setState(() {
        _chefName = _nameController.text.trim();
        _chefPhone = _phoneController.text.trim();
        _serviceArea = _areaController.text.trim();
      });

      if (!mounted) return;

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully!'),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update profile: $e')),
      );
    }
  }




  Widget _buildEditField(
      String label,
      TextEditingController controller,
      ) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }


  void _showProfileImage(String imagePath) {
    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(12),
          child: Stack(
            alignment: Alignment.topRight,
            children: [
              Center(
                child: InteractiveViewer(
                  minScale: 0.8,
                  maxScale: 4,
                  child: Image.asset(
                    imagePath,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 30,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: _isLoading
          ? const Center(
        child: CircularProgressIndicator(
          color: AppColors.orange,
        ),
      )
          : SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: 24),
              _buildProfileHeader(),
              const SizedBox(height: 24),
              _buildStatsRow(),
              const SizedBox(height: 24),
              _buildKitchenInfo(),
              const SizedBox(height: 24),
              _buildSectionTitle('ACCOUNT'),
              const SizedBox(height: 8),
              _buildMenuRow(
                context,
                icon: Icons.person_outline,
                title: 'Edit Profile',
                onTap: _showEditProfileDialog,
              ),
              _buildMenuRow(
                context,
                icon: Icons.restaurant_menu,
                title: 'Manage Menu',
                onTap: () {
                  Navigator.pushReplacement(context, MaterialPageRoute(
                    builder: (_) => const ChefDashboardScreen(),
                  ));
                },
              ),
              _buildMenuRow(
                context,
                icon: Icons.receipt_long_outlined,
                title: 'My Orders',
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(
                    builder: (_) => const ChefOrdersScreen(),
                  ));
                },
              ),
              _buildMenuRow(
                context,
                icon: Icons.attach_money,
                title: 'Earnings',
                trailing: _buildBadge('PKR 45K'),
                onTap: () => _showDemoSnack(context, 'Earnings (demo)'),
              ),
              const SizedBox(height: 24),
              _buildSectionTitle('APP'),
              const SizedBox(height: 8),
              _buildMenuRow(
                context,
                icon: Icons.notifications_outlined,
                title: 'Notifications',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const NotificationsScreen(),
                    ),
                  );
                },
              ),
              _buildMenuRow(
                context,
                icon: Icons.help_outline,
                title: 'Help & Support',
                onTap: () => _showHelpSupport(context),
              ),
              _buildMenuRow(
                context,
                icon: Icons.info_outline,
                title: 'About HostelBite',
                onTap: () => _showAboutHostelBite(context),
              ),
              _buildMenuRow(
                context,
                icon: Icons.star_border,
                title: 'Rate the App',
                onTap: () => _showDemoSnack(context, 'Rate app (demo)'),
              ),
              const SizedBox(height: 16),
              _buildMenuRow(
                context,
                icon: Icons.logout,
                title: 'Log Out',
                isDanger: true,
                onTap: () => _showLogoutDialog(context),
              ),
              const SizedBox(height: 24),
              Center(
                child: Text(
                  'HostelBite v1.0.0 · Made with ❤ in Lahore',
                  style: GoogleFonts.poppins(fontSize: 10, color: AppColors.grey),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(context),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Chef Profile',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.brown,
          ),
        ),
        GestureDetector(
          onTap: () => _showDemoSnack(context, 'Settings (demo)'),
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
            child: const Icon(Icons.settings_outlined, color: AppColors.orange, size: 20),
          ),
        ),
      ],
    );
  }

  Widget _buildProfileHeader() {
    String imagePath = 'assets/images/ayesha.png';

    if (_chefName.toLowerCase().contains('bilal')) {
      imagePath = 'assets/images/bilal.jpg';
    } else if (_chefName.toLowerCase().contains('fatima')) {
      imagePath = 'assets/images/fatima.jpg';
    }
    return Center(
      child: Column(
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.orange, width: 3),
            ),
            child: GestureDetector(
              onTap: () => _showProfileImage(imagePath),
              child: ClipOval(
                child: Image.asset(
                  imagePath,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.person,
                    color: AppColors.orange,
                    size: 55,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _chefName.isEmpty ? 'Chef' : _chefName,
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.brown,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _chefEmail,
            style: GoogleFonts.poppins(fontSize: 11, color: AppColors.grey),
          ),
          Text(
            _chefPhone,
            style: GoogleFonts.poppins(fontSize: 11, color: AppColors.grey),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildBadge('✓ Verified Chef', color: AppColors.green, bg: AppColors.green.withOpacity(0.12)),
              const SizedBox(width: 6),
              _buildBadge('Home Chef', color: AppColors.orange, bg: AppColors.orange.withOpacity(0.12)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(String text, {Color? color, Color? bg}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg ?? AppColors.orange,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color ?? AppColors.white,
        ),
      ),
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        _buildStatBox('12', 'Meals'),
        const SizedBox(width: 10),
        _buildStatBox('48', 'Orders'),
        const SizedBox(width: 10),
        _buildStatBox('4.9', 'Rating'),
      ],
    );
  }

  Widget _buildStatBox(String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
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
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.orange,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: GoogleFonts.poppins(fontSize: 10, color: AppColors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKitchenInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('KITCHEN INFO'),
        const SizedBox(height: 8),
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
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      color: AppColors.peach,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.location_on, color: AppColors.orange, size: 16),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Kitchen Area',
                          style: GoogleFonts.poppins(fontSize: 11, color: AppColors.grey),
                        ),
                        Text(
                          _serviceArea.isEmpty ? 'Not added' : _serviceArea,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.brown,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Divider(color: AppColors.border, height: 1),
              ),
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      color: AppColors.peach,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.access_time, color: AppColors.orange, size: 16),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Working Hours',
                          style: GoogleFonts.poppins(fontSize: 11, color: AppColors.grey),
                        ),
                        Text(
                          '11 AM – 9 PM',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.brown,
                          ),
                        ),
                      ],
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
                  Row(
                    children: [
                      Icon(
                        Icons.circle,
                        color: _isAvailable ? AppColors.green : AppColors.grey,
                        size: 10,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Availability',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.brown,
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _isAvailable = !_isAvailable;
                      });
                      _showDemoSnack(
                        context,
                        _isAvailable ? 'You are now available' : 'You are now unavailable',
                      );
                    },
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
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppColors.grey,
          letterSpacing: 1,
        ),
      ),
    );
  }

  Widget _buildMenuRow(
      BuildContext context, {
        required IconData icon,
        required String title,
        required VoidCallback onTap,
        Widget? trailing,
        bool isDanger = false,
      }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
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
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: isDanger ? AppColors.red.withOpacity(0.10) : AppColors.peach,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: isDanger ? AppColors.red : AppColors.orange,
                size: 16,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isDanger ? AppColors.red : AppColors.brown,
                ),
              ),
            ),
            trailing ??
                Icon(
                  Icons.chevron_right,
                  color: isDanger ? AppColors.red : AppColors.grey,
                  size: 18,
                ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav(BuildContext context) {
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
          _buildNavItem(Icons.home, 'Dashboard', false, () {
            Navigator.pushReplacement(context, MaterialPageRoute(
              builder: (_) => const ChefDashboardScreen(),
            ));
          }),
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
          _buildNavItem(Icons.person, 'Profile', true, () {}),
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

  void _showDemoSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.orange,
        duration: const Duration(seconds: 1),
      ),
    );
  }


  void _showHelpSupport(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
        title: const Row(
          children: [
            Icon(Icons.support_agent, color: Colors.deepOrange),
            SizedBox(width: 10),
            Text('Help & Support'),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Need help with HostelBite?',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.shopping_bag_outlined),
              title: Text('Order Help'),
              subtitle: Text('Track your orders and check their status.'),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.person_outline),
              title: Text('Account Help'),
              subtitle: Text('Manage your profile and account details.'),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.location_on_outlined),
              title: Text('Delivery Help'),
              subtitle: Text('Manage your delivery address.'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }


  void _showAboutHostelBite(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/images/logoimg.png',
                height: 85,
                width: 85,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 16),
              const Text(
                'HostelBite',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                '& Tiffin Share',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 16),
              const Text(
                'Connecting hostel residents and office workers '
                    'with homemade meals prepared by local home chefs.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 18),
              const Text(
                'Version 1.0.0',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              const Text('Made with ❤️ in Lahore'),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }





  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: AppColors.peach,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.restaurant, color: AppColors.orange, size: 32),
              ),
              const SizedBox(height: 16),
              Text(
                'About HostelBite',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.brown,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'HostelBite & Tiffin Share connects home chefs with customers who love homemade food.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(fontSize: 13, color: AppColors.grey, height: 1.5),
              ),
              const SizedBox(height: 12),
              Text(
                'Version 1.0.0\nMade with ❤ in Lahore',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(fontSize: 10, color: AppColors.grey),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.orange,
                    foregroundColor: AppColors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: Text(
                    'Close',
                    style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Log Out?',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: AppColors.brown),
        ),
        content: Text(
          'Are you sure you want to log out of HostelBite?',
          style: GoogleFonts.poppins(fontSize: 13, color: AppColors.grey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: GoogleFonts.poppins(color: AppColors.grey)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);

              try {
                await AuthRepository().logout();

                if (!context.mounted) return;

                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                      (route) => false,
                );
              } catch (e) {
                if (!context.mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Unable to log out. Please try again.'),
                  ),
                );
              }
            },
            child: Text(
              'Log Out',
              style: GoogleFonts.poppins(color: AppColors.red, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}