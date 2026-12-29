import 'package:flutter_bloc/flutter_bloc.dart';

import '../../repositories/menu_repository.dart';
import 'menu_event.dart';
import 'menu_state.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MenuBloc extends Bloc<MenuEvent, MenuState> {
  final MenuRepository menuRepository;

  MenuBloc({required this.menuRepository}) : super(MenuInitial()) {

    // Load meals
// Load meals
    on<LoadMenuItems>((event, emit) async {
      emit(MenuLoading());

      try {
        final items = await menuRepository.getMenuItems();
        emit(MenuLoaded(items));
      } catch (e) {
        emit(MenuError(e.toString()));
      }
    });

  //Add new meal
    on<AddMenuItem>((event, emit)async{
      try{
        await menuRepository.addMenuItem(event.item);

        final items= await menuRepository.getMenuItems();

        emit(MenuLoaded(items));
      }catch(e){
        emit(MenuError(e.toString()));
      }
    });

    // Update existing meal
    on<UpdateMenuItem>((event, emit) async {
      try {
        await menuRepository.updateMenuItem(event.item);

        print('Updated meal: ${event.item.name}');
        print('Updated price: ${event.item.price}');
        print('Meal ID: ${event.item.id}');

        final items = await menuRepository.getMenuItems();

        final updatedMeal =
        items.firstWhere((meal) => meal.id == event.item.id);

        print('Database price: ${updatedMeal.price}');

        emit(MenuLoaded(items));
      } catch (e) {
        emit(MenuError(e.toString()));
      }
    });

    // Delete existing meal
    on<DeleteMenuItem>((event, emit) async {
      try {
        await menuRepository.deleteMenuItem(event.id);

        final items = await menuRepository.getMenuItems();
        print('Total meals loaded: ${items.length}');
        for (final meal in items) {
          print('${meal.name} | Available: ${meal.isAvailable}');
        }

        emit(MenuLoaded(items));
      } catch (e) {
        emit(MenuError(e.toString()));
      }
    });

  }
}