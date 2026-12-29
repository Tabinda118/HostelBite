import '../database/database_helper.dart';

class FavoriteRepository {
  final DatabaseHelper databaseHelper;

  FavoriteRepository({required this.databaseHelper});

  // Add karna favorite food
  Future<int> addFavorite(Map<String, dynamic> data) async {
    return await databaseHelper.insertFavorite(data);
  }

  // Get customer favorites
  Future<List<Map<String, dynamic>>> getFavorites(
      String customerId) async {
    return await databaseHelper.getFavorites(customerId);
  }

  // Remove favorite
  Future<int> removeFavorite(String customerId, String mealId) async {
    return await databaseHelper.deleteFavorite(customerId, mealId);
  }
}