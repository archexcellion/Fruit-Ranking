/*
* File: fruit.dart
* Description: Defines the Fruit class and a list of sample fruits.
*
* Notes:
* - The Fruit class has properties for name, price, image path, and price history.
* - The fruits list contains sample data for three fruits: Apple, Banana, and Cherry.
* - Each fruit has a price history that can be used for analysis or visualization.
*
* Author: <Jakphat Jirayoungyeun / Endfield>
* Course: Mobile Application Development Framework
*/

/// The `Fruit` class represents a type of fruit with associated properties.
/// 
/// Fields:
/// - name: The name of the fruit (e.g., "Apple").
/// - price: The current price of the fruit in Thai Baht per kilogram.
/// - img: The file path to an image representing the fruit.
/// - fruitPriceHistory: A list of historical prices for the fruit, which can be used for analysis or visualization.
/// 
/// Usage:
/// - Create an instance of `Fruit` by providing the required fields.
/// - Access the properties of the fruit instance to retrieve information about the fruit.
class Fruit {
  final String name;
  final int price;
  final String img;
  final List<int> fruitPriceHistory;

  Fruit({required this.name, required this.price, required this.img, required this.fruitPriceHistory});
}

/// A list of sample fruits with their properties and price history.
final List<Fruit> fruits = [
    Fruit(
      name: 'Apple', price: 31, img: 'assets/images/apple.png',
      fruitPriceHistory: [30, 28, 25, 27, 30, 32, 31],
    ),
    Fruit(
      name: 'Banana', price: 19, img: 'assets/images/banana.png',
      fruitPriceHistory : [20, 18, 22, 19, 20, 21, 19],
    ),
    Fruit(
      name: 'Cherry', price: 250, img: 'assets/images/cherry.png',
      fruitPriceHistory: [200, 190, 210, 205, 200, 205, 250],
    ),
  ];
