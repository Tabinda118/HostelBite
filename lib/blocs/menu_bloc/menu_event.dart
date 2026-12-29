import '../../models/menu_item_model.dart';

//Ye parent class hai. Baaki saare events isi se inherit karte hain.
abstract class MenuEvent {}

//LoadMenuItems — SQLite se meals ki list load karne ke liye.
//- Customer ne meals screen open ki → LoadMenuItems
class LoadMenuItems extends MenuEvent {}

//AddMenuItem — Naya meal add karne ke liye.
//Chef ne Add Meal button press kiya → AddMenuItem
class AddMenuItem extends MenuEvent {
  final MenuItemModel item;

  AddMenuItem(this.item);
}

//UpdateMenuItem — Existing meal edit karne ke liye.
//Chef ne Edit button press kiya → UpdateMenuItem
class UpdateMenuItem extends MenuEvent {
  final MenuItemModel item;

  UpdateMenuItem(this.item);
}

// DeleteMenuItem — Meal delete karne ke liye.
//Chef ne Delete button press kiya → DeleteMenuItem
class DeleteMenuItem extends MenuEvent {
  final String id;

  DeleteMenuItem(this.id);
}