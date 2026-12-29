abstract class FavoriteEvent {}

//LoadFavorites — Customer ke saved favorites load karna.
class LoadFavorites extends FavoriteEvent{
  final String customerId;

  LoadFavorites(this.customerId);
}
//AddFavorite — Meal ko favorite karna.
class AddFavorites extends FavoriteEvent{
  final String customerId;
  final String mealId;

  AddFavorites(this.customerId, this.mealId);
}

//1. RemoveFavorite — Favorite remove karna.
class RemoveFavorite extends FavoriteEvent{
  final String customerId;
  final String mealId;

  RemoveFavorite(this.customerId, this.mealId);
}