class ExpenseModel {
  final int id;
  final int? carId;
  final String carName;
  final String category;
  final String title;
  final double amount;
  final DateTime date;
  final String description;

  ExpenseModel({
    required this.id,
    this.carId,
    required this.carName,
    required this.category,
    required this.title,
    required this.amount,
    required this.date,
    required this.description,
  });

  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    return ExpenseModel(
      id: int.parse(json['id'].toString()),
      carId: json['car_id'] == null
          ? null
          : int.parse(json['car_id'].toString()),
      carName: json['brand'] == null
          ? 'General Expense'
          : '${json['brand']} ${json['model']}',
      category: json['category'] ?? '',
      title: json['title'] ?? '',
      amount: double.parse(json['amount'].toString()),
      date: DateTime.parse(json['expense_date'].toString()),
      description: json['description'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'car_id': carId,
      'title': title,
      'category': category,
      'amount': amount,
      'expense_date':
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
      'description': description,
    };
  }
}
