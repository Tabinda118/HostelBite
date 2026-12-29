abstract class FavoriteState {}

//FavoriteInitial — Starting state.
class FavoriteInitial extends FavoriteState{}

//FavoriteLoading — Favorites load ho rahe hain.
class FavoriteLoading extends FavoriteState{}
//FavoriteLoaded — Favorites mil gaye. yani successfully load
class FavoriteLoaded extends FavoriteState{
  final List<Map<String,dynamic>> favorites;

  FavoriteLoaded(this.favorites);
}
//- FavoriteError — Error aa gaya.
class FavoriteError extends FavoriteState{
  final String message;

  FavoriteError(this.message);
}