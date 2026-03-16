/*
* File: home_page.dart
* Description: Defines the MyHomePage widget and its associated logic.
*
* Notes:
* - This widget represents the main page of the application.
* - It displays a list of fruits with their details and allows sorting by price change.
*
* Author: <Jakphat Jirayoungyeun / Endfield>
* Course: Mobile Application Development Framework
*/

// lib/home_page.dart
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

/// Import data model
import 'data/fruit.dart';

/// Import other pages
import 'post_page.dart';
import 'filter_page.dart';

/// The `MyHomePage` widget is the main page of the application, displaying a list of fruits and their details.
/// 
/// Fields:
/// - _selectedIndex: Tracks the currently selected index of the bottom navigation bar.
/// - _sortMode: Determines the current sorting mode for the fruit list (0 = none, 1 = percent desc, 2 = percent asc).
///
/// Usage:
/// - This widget is typically used as the home page of the app, showing a list of fruits with their price trends and allowing users to navigate to filter and post pages.
/// - The app bar includes a search bar for filtering fruits by name and an icon button to toggle sorting modes.
/// - Each fruit item displays its name, a sparkline chart of its price history, and the current price with percentage change from the previous price.
/// - Tapping on a fruit item navigates to the `PostPage` with the selected fruit's name as an initial parameter.
/// - The bottom navigation bar allows users to navigate to the `FilterPage` and `PostPage`.
/// - The `SparklineChart` widget is used to display a small line chart of the fruit's price history within each list item.
/// - The `MySearchDelegate` class is a custom search delegate that provides search functionality for filtering the fruit list based on user input. 
/// - The search results are displayed in a list format similar to the main fruit list, showing matching fruits based on the search query.
/// - The sorting functionality allows users to sort the fruit list by percentage change in price, either in ascending or descending order, or to disable sorting altogether.
/// - The UI is designed to be responsive and visually appealing, with appropriate use of colors, padding, and typography to enhance user experience.
/// - Error handling is implemented in the `SparklineChart` to catch and log any exceptions that may occur during the chart rendering process, ensuring that the app remains stable even if there are issues with the price data.
class MyHomePage extends StatefulWidget {
  @override
  _MyHomePageState createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _selectedIndex = 0;
  /// 0 = none, 1 = percent desc, 2 = percent asc
  int _sortMode = 0;

  /// Returns the percentage change in price for a given fruit based on its price history.
  /// 
  /// Calculates the percentage change from the previous price to the current price.
  /// If there is no price history, it returns 0.0. If the base price is zero, it also returns 0.0 to avoid division by zero.
  double _percentChangeFor(Fruit fruit) {
    final hist = fruit.fruitPriceHistory;
    if (hist.isEmpty) return 0.0;
    final base = hist.length >= 2 ? hist[hist.length - 2].toDouble() : hist.last.toDouble();
    if (base == 0) return 0.0;
    return ((fruit.price.toDouble() - base) / base) * 100.0;
  }

  /// Toggles the sorting mode for the fruit list when the user taps the sort icon in the app bar.
  void _toggleSortMode() {
    setState(() {
      _sortMode = (_sortMode + 1) % 3;
    });
  }

  /// Builds the UI for the home page, including the app bar with search and sorting functionality, the list of fruits with their details, and the bottom navigation bar for navigating to other pages.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('FRUIT RANKING'),
        actions: [
          IconButton(
            tooltip: _sortMode == 0
                ? 'Sort by % (none)'
                : _sortMode == 1
                    ? 'Sort by % (desc)'
                    : 'Sort by % (asc)',
            icon: Icon(_sortMode == 0
                ? Icons.sort
                : _sortMode == 1
                    ? Icons.arrow_downward
                    : Icons.arrow_upward
                    ),
            onPressed: _toggleSortMode,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Padding(
            /// reduced left padding so the search icon sits more to the left
            padding: const EdgeInsets.fromLTRB(8, 0, 16, 12),
            child: SearchBar(
              hintText: 'ค้นหาผลไม้',
              leading: const Padding(
                padding: EdgeInsets.only(left: 4),
                child: Icon(Icons.search),
              ),
              readOnly: true,
              onTap: () async {
                await showSearch(
                  context: context,
                  delegate: MySearchDelegate(fruits),
                );
                /// After the search page is popped, we can perform any necessary actions here if needed.
                /// Currently, we just ensure that the widget is still mounted before doing anything further.
                if (!mounted) return;
              },
            ),
          ),
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        itemCount: fruits.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {

          /// Create a sorted view without mutating original list
          final display = List<Fruit>.from(fruits);
          if (_sortMode == 1) {
            display.sort((a, b) => _percentChangeFor(b).compareTo(_percentChangeFor(a)));
          } else if (_sortMode == 2) {
            display.sort((a, b) => _percentChangeFor(a).compareTo(_percentChangeFor(b)));
          }
          final fruit = display[index];
          final hist = fruit.fruitPriceHistory;
          double? base;
          if (hist.isNotEmpty) {
            base = hist.length >= 2 ? hist[hist.length - 2].toDouble() : hist.last.toDouble();
          }
          String? percentText;
          Color percentColor = Colors.grey;
          if (base != null && base > 0 && fruit.price > 0) {
            final pct = ((fruit.price.toDouble() - base) / base) * 100.0;
            percentText = (pct >= 0 ? '+' : '-') + pct.abs().toStringAsFixed(1) + '%';
            percentColor = pct > 0 ? Colors.redAccent : (pct < 0 ? Colors.green : Colors.grey);
          }
          return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
              leading: SizedBox(
                width: 56,
                height: 56,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Image.asset(
                    fruit.img,
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) => Container(color: Colors.grey[300]),
                  ),
                ),
              ),
              title: Row(
                children: [
                  Expanded(child: Text(fruit.name, style: const TextStyle(fontSize: 18, color: Colors.black87))),
                  const SizedBox(width: 12),
                  SizedBox(width: 120, height: 36, child: SparklineChart(prices: fruit.fruitPriceHistory, lineColor: Colors.blueAccent)),
                ],
              ),
              trailing: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (percentText != null) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(color: percentColor.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
                      child: Text(percentText, style: TextStyle(color: percentColor, fontWeight: FontWeight.w600, fontSize: 12)),
                    ),
                    const SizedBox(height: 4),
                  ],
                  fruit.price <= 0
                      ? Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: Colors.green[600], borderRadius: BorderRadius.circular(20)),
                          child: const Text('Free', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        )
                      : Text('ราคา: ${fruit.price} บาท', style: const TextStyle(fontSize: 14, color: Colors.black87)),
                ],
              ),
              onTap: () {
                if (!mounted) return;
                Navigator.push(context, MaterialPageRoute(builder: (context) => PostPage(initialFruit: fruit.name)));
              },
            ),
          );
        },
      ),
      bottomNavigationBar: Theme(
        data: Theme.of(context).copyWith(canvasColor: Colors.green, splashFactory: NoSplash.splashFactory),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) {
            if (index == 0) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => FilterPage()),
              );
            } else if (index == 1) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => PostPage(initialFruit: null)),
              );
            }
          },
          items: <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: const Icon(Icons.camera),
              label: 'Filter',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.post_add),
              label: 'Post',
            ),
          ],
        ),
      ),
    );
  }
}

/// The `MySearchDelegate` class is a custom search delegate that provides search functionality for filtering the fruit list based on user input.
/// 
/// Fields:
/// - fruits: A list of `Fruit` objects that represents the data to be searched through.
/// 
/// Usage:
/// - This search delegate is used in the `MyHomePage` when the user taps on the search icon.
class MySearchDelegate extends SearchDelegate {
  MySearchDelegate(this.fruits);

  final List<Fruit> fruits;

  /// Builds the leading widget for the search delegate, which is an icon button that allows the user to close the search interface and return to the previous screen.
  @override
  Widget? buildLeading(BuildContext context) => IconButton(
    icon: const Icon(Icons.arrow_back),
    onPressed: () => close(context, null),
  );

  /// Builds the action widgets for the search delegate, which includes an icon button that allows the user to clear the search query.
  @override
  List<Widget>? buildActions(BuildContext context) => [
    IconButton(icon: const Icon(Icons.clear), onPressed: () => query = ''),
  ];

  /// Builds the results widget for the search delegate, which displays a list of fruits that match the search query.
  @override
  Widget buildResults(BuildContext context) {
    final results = _filterFruits(query);

    return _buildResultsList(results);
  }

  /// Builds the suggestions widget for the search delegate, which displays a list of fruits that match the search query.
  @override
  Widget buildSuggestions(BuildContext context) {
    final suggestions = _filterFruits(query);

    return _buildResultsList(suggestions);
  }

  /// Returns a list of fruits that match the search query.
  ///  
  /// The search is case-insensitive and checks if the fruit's name contains the query text. If the query is empty, it returns the full list of fruits.
  List<Fruit> _filterFruits(String input) {
    final queryText = input.trim().toLowerCase();
    if (queryText.isEmpty) {
      return fruits;
    }

    return fruits
        .where((fruit) => fruit.name.toLowerCase().contains(queryText))
        .toList();
  }

  /// Returns a widget that displays the search results in a list format.
  ///
  /// If the results list is empty, it shows a message indicating that no fruits were found matching the search query. Otherwise, it builds a list view of the matching fruits, displaying their name, price history sparkline, current price, and percentage change from the previous price. Tapping on a fruit item navigates to the `PostPage` with the selected fruit's name as an initial parameter.
  Widget _buildResultsList(List<Fruit> results) {
    if (results.isEmpty) {
      return Center(child: Text('ไม่พบผลไม้ "$query"'));
    }

    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        final fruit = results[index];
        final hist = fruit.fruitPriceHistory;
        double? base;
        if (hist.isNotEmpty) {
          base = hist.length >= 2 ? hist[hist.length - 2].toDouble() : hist.last.toDouble();
        }
        String? percentText;
        Color percentColor = Colors.grey;
        if (base != null && base > 0 && fruit.price > 0) {
          final pct = ((fruit.price.toDouble() - base) / base) * 100.0;
          percentText = (pct >= 0 ? '+' : '-') + pct.abs().toStringAsFixed(1) + '%';
          percentColor = pct > 0 ? Colors.redAccent : (pct < 0 ? Colors.green : Colors.grey);
        }

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
            leading: SizedBox(
              width: 56,
              height: 56,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.asset(
                  fruit.img,
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                  errorBuilder: (c, e, s) => Container(color: Colors.grey[300]),
                ),
              ),
            ),
            title: Text(fruit.name, style: const TextStyle(fontSize: 18, color: Colors.black87)),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: SizedBox(
                height: 48,
                child: SparklineChart(prices: fruit.fruitPriceHistory, lineColor: Colors.blueAccent),
              ),
            ),
            trailing: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (percentText != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: percentColor.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
                    child: Text(percentText, style: TextStyle(color: percentColor, fontWeight: FontWeight.w600, fontSize: 12)),
                  ),
                  const SizedBox(height: 4),
                ],
                fruit.price <= 0
                    ? Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: Colors.green[600], borderRadius: BorderRadius.circular(20)),
                        child: const Text('Free', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      )
                    : Text('ราคา: ${fruit.price} บาท', style: const TextStyle(fontSize: 14, color: Colors.black87)),
              ],
            ),
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => PostPage(initialFruit: fruit.name)));
            },
          ),
        );
      },
    );
  }
}

/// The `SparklineChart` widget is a custom widget that displays a small line chart (sparkline) representing the price history of a fruit.
///
/// Fields:
/// - prices: A list of integers representing the price history of the fruit.
/// - lineColor: An optional color for the line in the chart. If not provided,
///   the chart will use the theme's primary color.
/// Usage:
/// - This widget is used within the `MyHomePage` to display a visual representation of the price history for each fruit in the list. It takes the price history data and renders a line chart using the `fl_chart` package. If there are any issues with the price data, it catches exceptions and logs them without crashing the app, returning an empty widget instead.
/// - The chart is designed to be compact and visually appealing, fitting within the constraints of the list item while still providing a clear indication of price trends over time.
/// - The `SparklineChart` handles edge cases such as empty price history or invalid data gracefully, ensuring that the overall user experience remains smooth and informative even when there are issues with the underlying data.
class SparklineChart extends StatelessWidget {
  const SparklineChart({Key? key, required this.prices, this.lineColor}) : super(key: key);

  final List<int> prices;
  final Color? lineColor;

  @override
  Widget build(BuildContext context) {
    if (prices.isEmpty) return const SizedBox.shrink();

    try {
      final spots = List<FlSpot>.generate(
        prices.length,
        (i) => FlSpot(i.toDouble(), prices[i].toDouble()),
      );

      final minY = prices.reduce((a, b) => a < b ? a : b).toDouble();
      final maxY = prices.reduce((a, b) => a > b ? a : b).toDouble();

      return LineChart(
        LineChartData(
          gridData: FlGridData(show: false),
          titlesData: FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          minY: minY * 0.95,
          maxY: maxY * 1.05,
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: lineColor ?? Theme.of(context).primaryColor,
              barWidth: 2,
              dotData: FlDotData(show: false),
              belowBarData: BarAreaData(show: false),
            ),
          ],
        ),
      );
    } catch (e, st) {
      debugPrint('SparklineChart build error: $e\n$st');
      return const SizedBox.shrink();
    }
  }
}
