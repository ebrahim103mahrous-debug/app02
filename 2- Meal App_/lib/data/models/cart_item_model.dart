class CartItemModel {
  final String id;
  final String mealId;
  final String mealName;
  final String imageUrl;
  final double price; // adding price just for demo
  final int quantity;

  CartItemModel({
    required this.id,
    required this.mealId,
    required this.mealName,
    required this.imageUrl,
    required this.price,
    required this.quantity,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'mealId': mealId,
      'mealName': mealName,
      'imageUrl': imageUrl,
      'price': price,
      'quantity': quantity,
    };
  }

  factory CartItemModel.fromMap(Map<String, dynamic> map) {
    return CartItemModel(
      id: map['id'],
      mealId: map['mealId'],
      mealName: map['mealName'],
      imageUrl: map['imageUrl'],
      price: map['price'],
      quantity: map['quantity'],
    );
  }
}
