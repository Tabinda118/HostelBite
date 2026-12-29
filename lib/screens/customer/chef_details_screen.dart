
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hostel_bite/utils/app_colors.dart';
import 'package:hostel_bite/screens/customer/meal_details_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hostel_bite/widgets/meal_image.dart';
import '../../blocs/menu_bloc/menu_bloc.dart';
import '../../blocs/menu_bloc/menu_event.dart';
import '../../blocs/menu_bloc/menu_state.dart';


class ChefDetailsScreen extends StatefulWidget {
  final String chefName;
  final String specialty;
  final String image;
  final String coverImage;
  final String rating;
  final String chefId;

  const ChefDetailsScreen({
    super.key,
    required this.chefName,
    required this.specialty,
    required this.image,
    required this.coverImage,
    required this.rating,
    required this.chefId,
  });

  @override
  State<ChefDetailsScreen> createState() => _ChefDetailsScreenState();
}

class _ChefDetailsScreenState extends State<ChefDetailsScreen> {
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    context.read<MenuBloc>().add(LoadMenuItems());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        bottom: true,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeroSection(),
              const SizedBox(height: 48),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _buildChefName(),
              ),
              const SizedBox(height: 16),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _buildStatsCard(),
              ),

              const SizedBox(height: 24),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _buildAboutSection(),
              ),

              const SizedBox(height: 24),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _buildSpecialties(),
              ),

              const SizedBox(height: 24),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _buildReviews(),
              ),
              const SizedBox(height: 24),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _buildChefMenu(),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: null,
    );
  }

  Widget _buildHeroSection() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Image.asset(
          'assets/images/${widget.coverImage}',
          height: 220,
          width: double.infinity,
          fit: BoxFit.cover,
          alignment: widget.chefName == "Ayesha's Kitchen"
              ? const Alignment(0, 0.3)
              : const Alignment(0, -0.5),
          errorBuilder: (context, error, stackTrace) {
            return Container(
              height: 220,
              color: AppColors.peach,
              child: const Center(
                child: Icon(
                  Icons.restaurant,
                  size: 60,
                  color: AppColors.orange,
                ),
              ),
            );
          },
        ),

        Container(
          height: 220,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0x4D000000),
                Colors.transparent,
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),

        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildCircleButton(
                  Icons.arrow_back,
                      () {
                    Navigator.pop(context);
                  },
                ),

                _buildCircleButton(
                  _isFavorite
                      ? Icons.favorite
                      : Icons.favorite_border,
                      () {
                    setState(() {
                      _isFavorite = !_isFavorite;
                    });
                  },
                  color: _isFavorite
                      ? AppColors.red
                      : AppColors.orange,
                ),
              ],
            ),
          ),
        ),


        Positioned(
          bottom: -48,
          left: 20,
          child: Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.white,
                width: 4,
              ),
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/images/${widget.image}',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: AppColors.peach,
                    child: const Icon(
                      Icons.person,
                      size: 40,
                      color: AppColors.orange,
                    ),
                  );
                },
              ),
            ),
          ),
        ),

      ],
    );
  }


  Widget _buildCircleButton(
      IconData icon,
      VoidCallback onTap, {
        Color? color,
      }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: const BoxDecoration(
          color: AppColors.white,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: color ?? AppColors.orange,
          size: 20,
        ),
      ),
    );

  }

  Widget _buildChefName() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.chefName,
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: AppColors.brown,
          ),
        ),

        const SizedBox(height: 8),

        Text(
          '🍛 ${widget.specialty} · Home Cooked',
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: AppColors.grey,
          ),
        ),
      ],
    );
  }


  Widget _buildStatsCard() {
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
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.star,
                    color: AppColors.gold,
                    size: 16,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    widget.rating,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.brown,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '(248 reviews)',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: AppColors.grey,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  const Icon(
                    Icons.location_on,
                    color: AppColors.orange,
                    size: 14,
                  ),
                  const SizedBox(width: 2),
                  Text(
                    widget.chefName == 'Ayesha'
                        ? 'Model Town, Lahore'
                        : widget.chefName == 'Bilal Khan'
                        ? 'Johar Town, Lahore'
                        : 'Township, Lahore',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: AppColors.grey,
                    ),
                  ),
                ],
              ),
            ],
          ),

          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(
              color: AppColors.border,
              height: 1,
            ),
          ),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: AppColors.green.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Available Now',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.green,
                  ),
                ),
              ),
              Text(
                '11 AM – 9 PM',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: AppColors.grey,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }


  Widget _buildAboutSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'About',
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
          child: Text(
            widget.chefName == 'Ayesha'
                ? "I've been cooking authentic Pakistani home meals for 8+ years. Every dish is prepared fresh daily using pure desi ingredients and traditional recipes — just like home. Serving the Model Town community with love."
                : widget.chefName == 'Bilal Khan'
                ? "I specialize in preparing delicious fast food, flavorful snacks and satisfying meals. Every dish is freshly prepared using quality ingredients, with great taste and attention to detail."
                : "I love preparing fresh and delicious homemade meals for my customers. From traditional Pakistani dishes to everyday favorites, every meal is cooked with fresh ingredients, care and a homemade touch.",
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: AppColors.grey,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSpecialties() {
    final specialties = [
      'Desi',
      'Biryani',
      'Karahi',
      'Tiffin',
      'Roti',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Specialties',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.brown,
          ),
        ),

        const SizedBox(height: 12),

        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: specialties.length,
            separatorBuilder: (context, index) {
              return const SizedBox(width: 8);
            },
            itemBuilder: (context, index) {
              final isFirst = index == 0;

              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isFirst
                      ? AppColors.orange
                      : AppColors.peach,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  specialties[index],
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: isFirst
                        ? AppColors.white
                        : AppColors.orange,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
  Widget _buildReviews() {
    final reviews = [
      {
        'name': 'Sara Ahmed',
        'review': 'Delicious food! Just like homemade meals.',
        'rating': '5.0',
      },
      {
        'name': 'Ali Hassan',
        'review': 'Fresh food and great taste. Highly recommended!',
        'rating': '4.8',
      },
      {
        'name': 'Fatima Noor',
        'review': 'Loved the biryani. Will order again!',
        'rating': '5.0',
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Customer Reviews',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.brown,
          ),
        ),
        const SizedBox(height: 12),

        SizedBox(
          height: 145,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: reviews.length,
            separatorBuilder: (context, index) {
              return const SizedBox(width: 12);
            },
            itemBuilder: (context, index) {
              final review = reviews[index];

              return Container(
                width: 250,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            review['name']!,
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.brown,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.star,
                          color: Colors.amber,
                          size: 16,
                        ),
                        Text(
                          review['rating']!,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      review['review']!,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.grey,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }



  Widget _buildChefMenu() {
    final state = context.watch<MenuBloc>().state;

    if (state is! MenuLoaded) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }



    final meals = state.menuItems.where((meal) {
      return meal.chefId == widget.chefId && meal.isAvailable;
    }).toList();


    if (meals.isEmpty) {
      return const Center(
        child: Text('No meals available yet'),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Menu (${meals.length} meals)',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.brown,
          ),
        ),
        const SizedBox(height: 12),

        ...meals.map((meal) {
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: MealImage(
                    imagePath: meal.imageUrl,
                    width: 105,
                    height: 125,
                  ),
                ),
                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        meal.name,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.brown,
                        ),
                      ),
                      const SizedBox(height: 4),

                      Text(
                        meal.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: AppColors.grey,
                        ),
                      ),
                      const SizedBox(height: 7),



                      Text(
                        'PKR ${meal.price.toStringAsFixed(0)}',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.orange,
                        ),
                      ),
                      const SizedBox(height: 5),

                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => MealDetailsScreen(
                                  meal: meal,
                                ),
                              ),
                            );
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.orange,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            'View Details',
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
              ],
            ),
          );
        }),
      ],
    );
  }



  Widget _buildBottomBar() {
    return Container(
      margin: EdgeInsets.fromLTRB(
        16,
        8,
        16,
        16 + MediaQuery.of(context).padding.bottom,
      ),
      padding: const EdgeInsets.all(14),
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
    );
  }
}
