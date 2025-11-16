import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shoppinglist/data/categories.dart';
//import 'package:shoppinglist/data/dummy_items.dart';
import 'package:shoppinglist/models/grocery_item.dart';
import 'package:shoppinglist/screens/new_items.dart';
import 'package:http/http.dart' as http;

class GroceryLists extends StatefulWidget {
  const GroceryLists({super.key});

  @override
  State<GroceryLists> createState() => _GroceryListState();
}

class _GroceryListState extends State<GroceryLists> {
  List<GroceryItem> _mainListOfItems = [];
  late Future<List<GroceryItem>> _dataLoaded;

  Future<List<GroceryItem>> _loadData() async {
    final url = Uri.https('shopping-3c1d6-default-rtdb.firebaseio.com', 'shopping-list.json');
    // if (!mounted) return;
    final response = await http.get(url);
    if (response.statusCode >= 400) {
      throw Exception("Impossible d'acceder a l'url, aucunes données reçus");
    }
    if (response.body == 'null' || response.body.trim().isEmpty) {
      return [];
    }

    final Map<String, dynamic> itemsData = json.decode(response.body);
    final List<GroceryItem> loadItems = [];
    for (final item in itemsData.entries) {
      final dataCategory = categories.entries
          .firstWhere((element) => element.value.text == item.value['category'])
          .value;
      loadItems.add(
        GroceryItem(
          id: item.key,
          name: item.value["name"],
          quantity: item.value["quantity"],
          category: dataCategory,
        ),
      );
    }
    return loadItems;
  }

  void addItems() async {
    final newItems = await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => NewItems()));

    if (newItems == null) {
      return;
    }

    setState(() {
      _mainListOfItems.add(newItems);
    });
  }

  void _removeItem(GroceryItem item) async {
    final index = _mainListOfItems.indexOf(item);
    try {
      setState(() {
        _mainListOfItems.remove(item);
      });
      final url = Uri.https(
        'shopping-3c1d6-default-rtdb.firebaseio.com',
        'shopping-list/${item.id}.json',
      );
      final response = await http.delete(url);
      if (response.statusCode >= 400) {
        // setState(() {
        //   _mainListOfItems.insert(index, item);
        // });
      }
    } catch (error) {
      // setState(() {
      //   _mainListOfItems.insert(index, item);
      // });
    }
  }

  @override
  void initState() {
    super.initState();
    _dataLoaded = _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Liste d'achats"),
        centerTitle: true,
        actions: [IconButton(onPressed: addItems, icon: Icon(Icons.add))],
      ),
      body: FutureBuilder(
        future: _dataLoaded,
        builder: (context, data) {
          if (data.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (data.hasError) {
            return Center(child: Text(data.error.toString()));
          }

          if (data.data!.isEmpty) {
            return const Center(child: Text("Aucun article..."));
          }

          return ListView.builder(
            itemCount: data.data!.length,
            itemBuilder: (ctx, index) {
              return Dismissible(
                key: ValueKey(data.data![index].id),
                onDismissed: (direction) => _removeItem(data.data![index]),
                child: ListTile(
                  title: Text(data.data![index].name),
                  leading: Container(
                    width: 24,
                    height: 24,
                    color: data.data![index].category.ctgColor,
                  ),
                  trailing: Text(data.data![index].quantity.toString()),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
