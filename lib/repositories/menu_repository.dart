import '../database/database_helper.dart';
import '../models/menu_item_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MenuRepository {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final DatabaseHelper databaseHelper;
  MenuRepository({required this.databaseHelper});

  Future<int> addMenuItem(MenuItemModel item) async {
    await firestore
        .collection('menu_items')
        .doc(item.id)
        .set(item.toMap());

    final updated = await databaseHelper.updateMenuItem(
      item.id,
      item.toMap(),
    );

    if (updated == 0) {
      return await databaseHelper.insertMenuItem(item.toMap());
    }

    return updated;
  }


  Future<List<MenuItemModel>> getMenuItems() async {
    // Pehle local meals load karo
    final localData = await databaseHelper.getMenuItems();

    final localMeals = localData
        .map((item) => MenuItemModel.fromMap(item))
        .toList();

    try {
      // Firestore se online meals fetch karo
      final snapshot = await firestore.collection('menu_items').get();

      final Map<String, MenuItemModel> allMeals = {
        for (final meal in localMeals) meal.id: meal,
      };

      // Online meals local meals ko update karenge
      for (final doc in snapshot.docs) {
        final meal = MenuItemModel.fromMap({
          ...doc.data(),
          'id': doc.id,
        });

        allMeals[meal.id] = meal;

        final updated = await databaseHelper.updateMenuItem(
          meal.id,
          meal.toMap(),
        );

        if (updated == 0) {
          await databaseHelper.insertMenuItem(meal.toMap());
        }
      }

      return allMeals.values.toList();
    } catch (e) {
      // Internet unavailable ho toh local meals return karo
      return localMeals;
    }
  }

  Future<int> updateMenuItem(MenuItemModel item) async {
    await firestore
        .collection('menu_items')
        .doc(item.id)
        .set(item.toMap());

    final updated = await databaseHelper.updateMenuItem(
      item.id,
      item.toMap(),
    );

    if (updated == 0) {
      return await databaseHelper.insertMenuItem(item.toMap());
    }

    return updated;
  }


  Future<void> migrateOldMealsToFirestore(
      String chefId,
      String chefName,
      List<String> mealNames,
      ) async {
    final localData = await databaseHelper.getMenuItems();

    for (final data in localData) {
      final meal = MenuItemModel.fromMap(data);

      if (mealNames.contains(meal.name)) {
        final updatedMeal = MenuItemModel(
          id: meal.id,
          chefId: chefId,
          chefName: chefName,
          name: meal.name,
          description: meal.description,
          ingredients: meal.ingredients,
          prepTime: meal.prepTime,
          price: meal.price,
          halfPrice: meal.halfPrice,
          fullPrice: meal.fullPrice,
          familyPrice: meal.familyPrice,
          imageUrl: meal.imageUrl,
          isAvailable: meal.isAvailable,
          updatedAt: DateTime.now().toIso8601String(),
          category: meal.category,
        );

        await firestore
            .collection('menu_items')
            .doc(meal.id)
            .set(updatedMeal.toMap());

        await databaseHelper.updateMenuItem(
          meal.id,
          updatedMeal.toMap(),
        );
      }
    }
  }


  Future<int> deleteMenuItem(String id) async {
    await firestore.collection('menu_items').doc(id).delete();

    return await databaseHelper.deleteMenuItem(id);
  }
}