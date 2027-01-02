
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hostel_bite/utils/app_colors.dart';
import '../../models/menu_item_model.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hostel_bite/blocs/cart_bloc/cart_bloc.dart';
import 'package:hostel_bite/blocs/cart_bloc/cart_event.dart';
import 'package:hostel_bite/screens/customer/cart_screen.dart';
import '../../widgets/meal_image.dart';
import 'chef_details_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../blocs/favorite_bloc/favorite_bloc.dart';
import '../../blocs/favorite_bloc/favorite_event.dart';
import '../../blocs/favorite_bloc/favorite_state.dart';



class MealDetailsScreen extends StatefulWidget {
  final MenuItemModel meal;

  const MealDetailsScreen({
    super.key,
    required this.meal,
  });

  @override
  State<MealDetailsScreen> createState() => _MealDetailsScreenState();
}

class _MealDetailsScreenState extends State<MealDetailsScreen> {
  String _selectedPortion = 'Full';
  late int _selectedPrice;

  bool _isFavorite = false;
  bool _isFavoriteLoading = true;

  @override
  void initState() {
    super.initState();
    _selectedPrice = widget.meal.fullPrice.round();
    _loadFavoriteStatus();
  }
  int _quantity = 1;

  final TextEditingController _instructionsController =
  TextEditingController();

  int get _totalPrice => _selectedPrice * _quantity;

  @override
  void dispose() {
    _instructionsController.dispose();
    super.dispose();
  }



  Future<void> _loadFavoriteStatus() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final favorites = await context
        .read<FavoriteBloc>()
        .favoriteRepository
        .getFavorites(user.uid);

    if (!mounted) return;

    setState(() {
      _isFavorite = favorites.any(
            (item) => item['mealId'] == widget.meal.id,
      );
      _isFavoriteLoading = false;
    });
  }

  void _toggleFavorite() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    if (_isFavorite) {
      context.read<FavoriteBloc>().add(
        RemoveFavorite(user.uid, widget.meal.id),
      );
    } else {
      context.read<FavoriteBloc>().add(
        AddFavorites(user.uid, widget.meal.id),
      );
    }

    setState(() {
      _isFavorite = !_isFavorite;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Column(
            children: [
              Stack(
                children: [
                  MealImage(
                    imagePath: widget.meal.imageUrl,
                    height: 280,
                    width: double.infinity,
                  ),

                  Positioned(
                    left: 16,
                    bottom: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.orange,
                        border: Border.all(
                          color: AppColors.orange,
                          width: 1.5,
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Bestseller',
                        style: GoogleFonts.poppins(
                          color: AppColors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),

                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.arrow_back),
                            color: AppColors.white,
                          ),
                          IconButton(
                            onPressed: _isFavoriteLoading ? null : _toggleFavorite,
                            icon: Icon(
                              _isFavorite ? Icons.favorite : Icons.favorite_border,
                              color: _isFavorite ? Colors.red : AppColors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                  widget.meal.name,
                      style: GoogleFonts.poppins(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        color: AppColors.brown,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Row(
                      children: [
                        Text(
                          '🍛 ${widget.meal.category} · ',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: AppColors.grey,
                          ),
                        ),

                        GestureDetector(
                          onTap: () {
                            final chefName = widget.meal.chefName;

                            final chefImage = chefName == 'Bilal Khan'
                                ? 'bilal.jpg'
                                : chefName == 'Fatima'
                                ? 'fatima.jpg'
                                : chefName == 'Ayesha'
                                ? 'ayesha.png'
                                : '';

                            final chefCoverImage = chefName == 'Bilal Khan'
                                ? 'bilal_kitchen.jpg'
                                : chefName == 'Fatima'
                                ? 'fatima_kitchen.jpg'
                                : chefName == 'Ayesha'
                                ? 'ayesha_kitchen.png'
                                : '';

                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ChefDetailsScreen(
                                  chefName: chefName,
                                  specialty: widget.meal.category,
                                  image: chefImage,
                                  coverImage: chefCoverImage,
                                  rating: '4.9',
                                  chefId: widget.meal.chefId,
                                ),
                              ),
                            );
                          },
                          child: Text(
                            "by ${widget.meal.chefName}",
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              color: AppColors.orange,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Meal information container
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.star,
                                      color: AppColors.gold,
                                      size: 17,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '4.7',
                                      style: GoogleFonts.poppins(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.brown,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  '124 reviews',
                                  style: GoogleFonts.poppins(
                                    fontSize: 10,
                                    color: AppColors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          Container(
                            width: 1,
                            height: 40,
                            color: AppColors.border,
                          ),

                          Expanded(
                            child: Column(
                              children: [
                                const Icon(
                                  Icons.access_time,
                                  color: AppColors.orange,
                                  size: 17,
                                ),
                                Text(
                                  widget.meal.prepTime.isEmpty
                                      ? 'Not specified'
                                      : widget.meal.prepTime,
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.brown,
                                  ),
                                ),
                                Text(
                                  'Prep time',
                                  style: GoogleFonts.poppins(
                                    fontSize: 10,
                                    color: AppColors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          Container(
                            width: 1,
                            height: 40,
                            color: AppColors.border,
                          ),

                          Expanded(
                            child: Column(
                              children: [
                                Text(
                                  'Available',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.green,
                                  ),
                                ),
                                Text(
                                  '11 AM – 9 PM',
                                  style: GoogleFonts.poppins(
                                    fontSize: 10,
                                    color: AppColors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    Text(
                      'Description',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.brown,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      widget.meal.description,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: AppColors.grey,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 24),

                    Text(
                      'Ingredients',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.brown,
                      ),
                    ),

                    const SizedBox(height: 12),

                    if (widget.meal.ingredients.trim().isEmpty)
                      Text(
                        'Ingredients not provided',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: AppColors.grey,
                        ),
                      )
                    else
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: widget.meal.ingredients
                            .split(',')
                            .where((item) => item.trim().isNotEmpty)
                            .map(
                              (ingredient) => _buildIngredient(
                            '🥘',
                            ingredient.trim(),
                          ),
                        )
                            .toList(),
                      ),
                    const SizedBox(height: 24),

                    Text(
                      'Portion Size',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.brown,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        _buildPortion('Half', widget.meal.halfPrice.round()),
                        _buildPortion('Full', widget.meal.fullPrice.round()),
                        _buildPortion('Family', widget.meal.familyPrice.round()),
                      ],
                    ),

                    const SizedBox(height: 24),

                    Text(
                      'Special Instructions',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.brown,
                      ),
                    ),

                    const SizedBox(height: 10),

                    TextField(
                      controller: _instructionsController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: 'e.g. less spicy, no onion...',
                        filled: true,
                        fillColor: AppColors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),


      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          padding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 10,
          ),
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
            children: [
              // Total Price
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: AppColors.grey,
                    ),
                  ),
                  Text(
                    'PKR $_totalPrice',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.orange,
                    ),
                  ),
                ],
              ),

              const SizedBox(width: 4),

              // Decrease Quantity
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: AppColors.orange,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  padding: EdgeInsets.zero,
                  onPressed: () {
                    if (_quantity > 1) {
                      setState(() => _quantity--);
                    }
                  },
                  icon: const Icon(
                    Icons.remove,
                    color: AppColors.white,
                    size: 17,
                  ),
                ),
              ),

              // Quantity
              Text(
                '$_quantity',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.brown,
                ),
              ),

              // Increase Quantity
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: AppColors.orange,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  padding: EdgeInsets.zero,
                  onPressed: () {
                    if (_quantity < 10) {
                      setState(() => _quantity++);
                    }
                  },
                  icon: const Icon(
                    Icons.add,
                    color: AppColors.white,
                    size: 17,
                  ),
                ),
              ),

              const SizedBox(width: 4),

              // Add to Cart
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    context.read<CartBloc>().add(
                      AddToCart(
                        meal: widget.meal,
                        portion: _selectedPortion,
                        selectedPrice: _selectedPrice,
                        instructions: _instructionsController.text.trim(),
                        quantity: _quantity,
                      ),
                    );

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '${widget.meal.name} added to cart successfully!',
                        ),
                        backgroundColor: Colors.green,
                        duration: const Duration(seconds: 1),
                      ),
                    );

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const CartScreen(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.orange,
                    foregroundColor: AppColors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Add to Cart',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIngredient(String emoji, String name) {
    return Container(
      width: 90,
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 5),
          Text(
            name,
            style: GoogleFonts.poppins(
              fontSize: 9,
              color: AppColors.brown,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPortion(String name, int price) {
    bool isSelected = _selectedPortion == name;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedPortion = name;
            _selectedPrice = price;
          });
        },
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.orange : AppColors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              Text(
                name,
                style: GoogleFonts.poppins(
                  color: isSelected ? AppColors.white : AppColors.brown,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                'PKR $price',
                style: GoogleFonts.poppins(
                  color: isSelected ? AppColors.white : AppColors.orange,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
