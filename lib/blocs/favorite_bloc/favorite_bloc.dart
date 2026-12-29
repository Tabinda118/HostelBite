import 'package:flutter_bloc/flutter_bloc.dart';

import '../../repositories/favorite_repository.dart';
import 'favorite_event.dart';
import 'favorite_state.dart';

class FavoriteBloc extends Bloc<FavoriteEvent, FavoriteState> {
  final FavoriteRepository favoriteRepository;

  FavoriteBloc({required this.favoriteRepository})
      : super(FavoriteInitial()) {

    // Load favorites
    on<LoadFavorites>((event, emit) async {
      emit(FavoriteLoading());

      try {
        final favorites = await favoriteRepository.getFavorites(
          event.customerId,
        );

        emit(FavoriteLoaded(favorites));
      } catch (e) {
        emit(FavoriteError(e.toString()));
      }
    });

    //Add favorites
    on<AddFavorites>((event,emit)async{
      try{
        await favoriteRepository.addFavorite({
          'customerId': event.customerId,
          'mealId': event.mealId,
        });
        final favorites= await favoriteRepository.getFavorites(
          event.customerId,
        );
        emit(FavoriteLoaded(favorites));
      }catch(e){
        emit (FavoriteError(e.toString()));
      }
    });

    //Remove the favorite
    on<RemoveFavorite>((event, emit)async{
      try{
        await favoriteRepository.removeFavorite(
            event.customerId,
            event.mealId,
        );
        final favorites = await favoriteRepository.getFavorites(
          event.customerId,
        );
        emit(FavoriteLoaded(favorites));
      }catch(e){
        emit(FavoriteError(e.toString()));
      }
    });


  }
}