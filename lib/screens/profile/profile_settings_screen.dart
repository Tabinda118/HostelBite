import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hostel_bite/screens/customer/notifications_screen.dart';
import 'package:hostel_bite/utils/app_colors.dart';
import 'package:hostel_bite/screens/auth/login_screen.dart';
import 'package:hostel_bite/screens/customer/customer_home_screen.dart';
import 'package:hostel_bite/screens/customer/my_orders_screen.dart';

import 'package:hostel_bite/repositories/auth_repository.dart';

import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:hostel_bite/repositories/order_repository.dart';
import 'package:hostel_bite/repositories/favorite_repository.dart';
import 'package:hostel_bite/database/database_helper.dart';


class ProfileSettingsScreen extends StatefulWidget {
  const ProfileSettingsScreen({
    super.key,
    required this.onFavoritesTap,
  });

  final VoidCallback onFavoritesTap;

  @override
  State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {

  String _customerName = '';
  String _customerEmail = '';
  String _customerPhone = '';

  final ImagePicker _picker = ImagePicker();

  String? _profileImagePath;
  String _selectedAvatar = 'default';

  final TextEditingController _nameController =
  TextEditingController();

  final TextEditingController _phoneController =
  TextEditingController();

  bool _isSavingProfile = false;
  int _totalOrders = 0;
  int _totalFavorites = 0;




  @override
  void initState() {
    super.initState();
    _loadProfileData();
    _loadCustomerDetails();
    _loadStats();
  }


  Future<void> _loadStats() async {
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) return;

    try {
      // Favorites count from SQLite
      final favoriteRepository = FavoriteRepository(
        databaseHelper: DatabaseHelper.instance,
      );

      final favorites = await favoriteRepository.getFavorites(
        currentUser.uid,
      );

      // Orders count from Firestore + local Draft orders
      final orderRepository = OrderRepository(
        databaseHelper: DatabaseHelper.instance,
      );

      final orders = await orderRepository
          .streamOrdersFromFirestore()
          .first;

      if (!mounted) return;

      setState(() {
        _totalFavorites = favorites.length;
        _totalOrders = orders.length;
      });
    } catch (e) {
      debugPrint('Error loading profile stats: $e');
    }
  }


  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void>_loadProfileData()async{
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _profileImagePath= prefs.getString('profileImagePath');
      _selectedAvatar= prefs.getString('selectedAvatar')?? 'default';
    });
  }

  Future<void> _pickProfileImage() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (pickedFile == null) return;

    final directory = await getApplicationDocumentsDirectory();

    final savedImage = await File(pickedFile.path).copy(
      '${directory.path}/profile_picture.jpg',
    );

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('profileImagePath', savedImage.path);
    await prefs.setString('selectedAvatar', 'gallery');

    if (!mounted) return;

    setState(() {
      _profileImagePath = savedImage.path;
      _selectedAvatar = 'gallery';
    });
  }

  Future<void>_selectAvatar(String avatar)async{
    final prefs= await SharedPreferences.getInstance();

    await prefs.setString('selectedAvatar', avatar);
    await prefs.remove('profileImagePath');

    if(!mounted) return;
    setState(() {
      _selectedAvatar=avatar;
      _profileImagePath = null;
    });
  }


  void _showCustomerProfileImage() {
    if (_profileImagePath == null ||
        !File(_profileImagePath!).existsSync()) {
      return;
    }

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
                  child: Image.file(
                    File(_profileImagePath!),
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


  void _showHelpSupport(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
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


  Widget _buildProfileAvatar() {
    if (_profileImagePath != null &&
        File(_profileImagePath!).existsSync()) {
      return Image.file(
        File(_profileImagePath!),
        fit: BoxFit.cover,
      );
    }

    if (_selectedAvatar == 'male') {
      return const Icon(
        Icons.person,
        size: 65,
        color: Colors.blue,
      );
    }

    if (_selectedAvatar == 'female') {
      return const Icon(
        Icons.person,
        size: 65,
        color: Colors.pink,
      );
    }

    return const Icon(
      Icons.person_outline,
      size: 65,
      color: Colors.grey,
    );
  }


  void _showAvatarOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.person, color: Colors.blue),
                title: const Text('Male Avatar'),
                onTap: () {
                  Navigator.pop(context);
                  _selectAvatar('male');
                },
              ),
              ListTile(
                leading: const Icon(Icons.person, color: Colors.pink),
                title: const Text('Female Avatar'),
                onTap: () {
                  Navigator.pop(context);
                  _selectAvatar('female');
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  _pickProfileImage();
                },
              ),
              ListTile(
                leading: const Icon(Icons.restart_alt),
                title: const Text('Remove Photo / Default Avatar'),
                onTap: () {
                  Navigator.pop(context);
                  _selectAvatar('default');
                },
              ),
            ],
          ),
        );
      },
    );
  }


  Future<void> _loadCustomerDetails() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    if (!mounted) return;

    final data = doc.data() ?? {};

    setState(() {
      _customerName = data['name'] ?? 'Customer';
      _customerEmail = data['email'] ?? 'Not added';
      _customerPhone = data['phone'] ?? 'Not added';
    });
  }

  void _showEditProfileDialog() {
    _nameController.text = _customerName;
    _phoneController.text = _customerPhone;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Profile'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: _isSavingProfile ? null : _saveProfile,
              child: _isSavingProfile
                  ? const SizedBox(
                height: 18,
                width: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                ),
              )
                  : const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _saveProfile() async {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your name')),
      );
      return;
    }

    setState(() => _isSavingProfile = true);

    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;

      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .update({
        'name': name,
        'phone': phone,
      });

      setState(() {
        _customerName = name;
        _customerPhone = phone;
        _isSavingProfile = false;
      });

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully')),
        );
      }
    } catch (e) {
      setState(() => _isSavingProfile = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Profile update failed: $e')),
      );
    }
  }


  void _showManageAddresses(BuildContext context) {
    final controller = TextEditingController();
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    final addressesRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('addresses');

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          scrollable: true,
          title: const Text('Manage Addresses'),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: controller,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    hintText: 'Enter your complete delivery address',
                    prefixIcon: Icon(Icons.location_on_outlined),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final address = controller.text.trim();

                      if (address.isEmpty) return;

                      try {
                        await addressesRef.add({
                          'address': address,
                          'createdAt': FieldValue.serverTimestamp(),
                        });

                        controller.clear();

                        if (dialogContext.mounted) {
                          ScaffoldMessenger.of(dialogContext).showSnackBar(
                            const SnackBar(
                              content: Text('Address saved successfully'),
                            ),
                          );
                        }
                      } catch (e) {
                        if (dialogContext.mounted) {
                          ScaffoldMessenger.of(dialogContext).showSnackBar(
                            SnackBar(content: Text('Error: $e')),
                          );
                        }
                      }
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Add Address'),
                  ),
                ),

                const Divider(height: 24),

                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Saved Addresses',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),

                const SizedBox(height: 8),

                SizedBox(
                  height: 180,
                  child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream: addressesRef.snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return const Center(
                          child: Text('Could not load addresses'),
                        );
                      }

                      if (!snapshot.hasData) {
                        return const Center(
                          child: CircularProgressIndicator(),
                        );
                      }

                      final docs = snapshot.data!.docs;

                      if (docs.isEmpty) {
                        return const Center(
                          child: Text('No saved addresses yet.'),
                        );
                      }

                      return ListView.builder(
                        itemCount: docs.length,
                        itemBuilder: (context, index) {
                          final doc = docs[index];
                          final address = doc.data()['address'] ?? '';

                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(
                              Icons.home_outlined,
                              color: Colors.deepOrange,
                            ),
                            title: Text(address),
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                              onPressed: () async {
                                await addressesRef.doc(doc.id).delete();
                              },
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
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
              _buildHeader(context),
              const SizedBox(height: 24),
              _buildProfileHeader(),
              const SizedBox(height: 24),
              _buildStatsRow(),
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
                icon: Icons.location_on_outlined,
                title: 'Manage Delivery Addresses',
                onTap: () => _showManageAddresses(context),
              ),
              _buildMenuRow(
                context,
                icon: Icons.favorite_border,
                title: 'My Favorites',
                trailing: _buildBadge('3'),
                onTap: widget.onFavoritesTap,
              ),
              _buildMenuRow(
                context,
                icon: Icons.receipt_long_outlined,
                title: 'My Orders',
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(
                    builder: (_) => const MyOrdersScreen(),
                  ));
                },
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
                onTap: () => _showAboutHostelBite(context),              ),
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
          'Profile',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.brown,
          ),
        ),
      ],
    );
  }


  Widget _buildProfileHeader() {
    return Center(
      child: Column(
        children: [
          Stack(
            children: [
              GestureDetector(
                onTap: _showCustomerProfileImage,
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.orange,
                      width: 3,
                    ),
                  ),
                  child: ClipOval(
                    child: _buildProfileAvatar(),
                  ),
                ),
              ),

              Positioned(
                right: 0,
                bottom: 0,
                child: GestureDetector(
                  onTap: _showAvatarOptions,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.orange,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.white,
                        width: 2,
                      ),
                    ),
                    child: const Icon(
                      Icons.edit,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Text(
            _customerName.isEmpty ? 'Customer' : _customerName,
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.brown,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            _customerEmail,
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: AppColors.grey,
            ),
          ),

          Text(
            _customerPhone,
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: AppColors.grey,
            ),
          ),

          const SizedBox(height: 8),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildBadge(
                '✓ Verified',
                color: AppColors.green,
                bg: AppColors.green.withOpacity(0.12),
              ),
              const SizedBox(width: 6),
              _buildBadge(
                'Customer',
                color: AppColors.orange,
                bg: AppColors.orange.withOpacity(0.12),
              ),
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
        _buildStatBox(_totalOrders.toString(), 'Orders'),
        const SizedBox(width: 10),
        _buildStatBox(_totalFavorites.toString(), 'Favorites'),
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
          _buildNavItem(
            Icons.home,
            'Home',
            false,
                () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => const CustomerHomeScreen(),
              ),
            ),
          ),
          _buildNavItem(
            Icons.favorite_border,
            'Favorites',
            false,
                () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => const CustomerHomeScreen(
                    showFavoritesInitially: true,
                  ),
                ),
              );
            },
          ),
          _buildNavItem(
            Icons.receipt_long,
            'Orders',
            false,
                () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const MyOrdersScreen(),
              ),
            ),
          ),
          _buildNavItem(Icons.person, 'Profile', true, () {}),
        ],
      ),
    );
  }

  Widget _buildNavItem(
      IconData icon,
      String label,
      bool isActive,
      VoidCallback onTap,
      ) {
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
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(color: AppColors.grey),
            ),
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