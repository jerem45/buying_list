import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shoppinglist/data/categories.dart';
//import 'package:shoppinglist/data/dummy_items.dart';
import 'package:shoppinglist/models/grocery_item.dart';
import 'package:shoppinglist/screens/new_items.dart';
import 'package:http/http.dart' as http;

class GroceryList extends StatefulWidget {
  const GroceryList({super.key});

  @override
  State<GroceryList> createState() => _GroceryListState();
}

class _GroceryListState extends State<GroceryList> {
  List<GroceryItem> _mainListOfItems = [];
  String?
  _error; // Le sTring ? nomVariable signifie que si la valeur est pas null elle sera une string
  var _loadDataCircle = true;

  void _loadData() async {
    try {
      final url = Uri.https('shopping-3c1d6-default-rtdb.firebaseio.com', 'shopping-list.json');
      // if (!mounted) return;
      final response = await http.get(url);
      if (response.statusCode >= 400) {
        setState(() {
          _error = "Erreur lors du chargement des données...";
          return;
        });
      }
      if (response.body == 'null' || response.body.trim().isEmpty) {
        setState(() {
          _mainListOfItems = [];
          _error = null; // pas une “erreur”, juste aucune donnée
          _loadDataCircle = false;
        });
        return; // <- TRES important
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
      setState(() {
        _mainListOfItems = loadItems;
        _loadDataCircle = false;
      });
    } catch (error) {
      setState(() {
        _error = "Oups... $error";
        _loadDataCircle = false;
      });
    }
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
        setState(() {
          _mainListOfItems.insert(index, item);
        });
      }
    } catch (error) {
      setState(() {
        _mainListOfItems.insert(index, item);
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    Widget content = const Center(child: Text("Aucun article..."));
    if (_loadDataCircle) {
      content = const Center(child: CircularProgressIndicator());
    }
    if (_mainListOfItems.isNotEmpty) {
      content = ListView.builder(
        itemCount: _mainListOfItems.length,
        itemBuilder: (ctx, index) {
          return Dismissible(
            key: ValueKey(_mainListOfItems[index].id),
            onDismissed: (direction) => _removeItem(_mainListOfItems[index]),
            child: ListTile(
              title: Text(_mainListOfItems[index].name),
              leading: Container(
                width: 24,
                height: 24,
                color: _mainListOfItems[index].category.ctgColor,
              ),
              trailing: Text(_mainListOfItems[index].quantity.toString()),
            ),
          );
        },
      );
    }
    if (_error != null) {
      content = Center(child: Text(_error!));
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text("Liste d'achats"),
        centerTitle: true,
        actions: [IconButton(onPressed: addItems, icon: Icon(Icons.add))],
      ),
      body: content,
    );
  }
}
