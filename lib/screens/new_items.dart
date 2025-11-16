import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shoppinglist/data/categories.dart';
import 'package:shoppinglist/models/category.dart';
import 'package:http/http.dart' as http;
import 'package:shoppinglist/models/grocery_item.dart';

class NewItems extends StatefulWidget {
  const NewItems({super.key});
  @override
  State<NewItems> createState() => _NewItems();
}

class _NewItems extends State<NewItems> {
  final _formKey = GlobalKey<FormState>();
  var _nameArticle = '';
  var _quantityArticle = 1;
  var _selectedCtg = categories[Categories.vegetables]!;
  var isSending = false;
  void _saveItem() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      setState(() {
        isSending = true;
      });
      //les requests
      final url = Uri.https('shopping-3c1d6-default-rtdb.firebaseio.com', 'shopping-list.json');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'name': _nameArticle,
          'quantity': _quantityArticle,
          'category': _selectedCtg.text,
        }),
      ); // then((res) {} apres la ')'

      // Navigator.of(context).pop(
      // GroceryItem(
      //   id: DateTime.now().toString(),
      //   name: _nameArticle,
      //   quantity: _quantityArticle,
      //   category: _selectedCtg,
      // ),
      //);

      print(response.body);
      print(response.statusCode);

      final Map<String, dynamic> dbResp = jsonDecode(response.body);
      if (!context.mounted) {
        return;
      } else {
        Navigator.of(context).pop(
          GroceryItem(
            id: dbResp['name'],
            name: _nameArticle,
            quantity: _quantityArticle,
            category: _selectedCtg,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Ajouter un article"), centerTitle: true),
      body: Padding(
        padding: EdgeInsets.all(8),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                maxLength: 50,
                decoration: InputDecoration(label: Text("nom")),
                validator: (value) {
                  if (value == null || value.isEmpty || value.length <= 1) {
                    return 'Saisie incorrecte, merci de saisir entre 1 et 50 carractéres';
                  }
                  return null;
                },
                onSaved: (newValue) {
                  _nameArticle = newValue.toString();
                },
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextFormField(
                      keyboardType: TextInputType.numberWithOptions(),
                      initialValue: _quantityArticle.toString(),
                      decoration: InputDecoration(label: Text("quantité")),
                      validator: (value) {
                        if (value == null || value.isEmpty || int.tryParse(value)! <= 0) {
                          return 'Saisie du nombre incorrecte, merci de saisir un nombre supérieur a :  0';
                        }
                        return null;
                      },
                      onSaved: (newValue) {
                        _quantityArticle = int.parse(newValue!);
                      },
                    ),
                  ),
                  SizedBox(width: 50),
                  Expanded(
                    child: DropdownButtonFormField(
                      initialValue: _selectedCtg,
                      items: [
                        for (final data in categories.entries)
                          DropdownMenuItem(
                            value: data.value,
                            child: Row(
                              children: [
                                Container(width: 12, height: 12, color: data.value.ctgColor),
                                SizedBox(width: 5),
                                Text(data.value.text),
                              ],
                            ),
                          ),
                      ],
                      onChanged: (value) {
                        _selectedCtg = value!;
                      },
                    ),
                  ),
                ],
              ),
              SizedBox(height: 25),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: isSending
                        ? null
                        : () {
                            _formKey.currentState!.reset();
                          },
                    child: Text("Reinitialiser"),
                  ),
                  SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: isSending ? null : _saveItem,
                    child: isSending
                        ? SizedBox(width: 16, height: 16, child: CircularProgressIndicator())
                        : Text("Ajouter l'article"),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
