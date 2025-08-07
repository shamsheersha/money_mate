import 'package:hive/hive.dart';

part 'transaction.g.dart';

@HiveType(typeId: 0)
class Transaction extends HiveObject {
  @HiveField(0)
  final double amount;

  @HiveField(1)
  final String type;

  @HiveField(2)
  final String category;

  @HiveField(3)
  final DateTime date;

  @HiveField(4)
  final String description;

  @HiveField(5)
  final String userId;

  Transaction({
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
    required this.description,
    required this.userId,
  });
}
