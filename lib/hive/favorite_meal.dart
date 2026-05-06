import 'package:hive/hive.dart';

part 'favorite_meal.g.dart';

@HiveType(typeId: 0)
class FavoriteMeal extends HiveObject {
  @HiveField(0)
  final String idMeal;

  @HiveField(1)
  final String strMeal;

  @HiveField(2)
  final String strMealThumb;

  FavoriteMeal({
    required this.idMeal,
    required this.strMeal,
    required this.strMealThumb,
  });
}
