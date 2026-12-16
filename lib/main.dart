import 'package:flutter/material.dart';

import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const BakeryApp());
}

class BakeryApp extends StatelessWidget {
  const BakeryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Bakery Costing',
      theme: ThemeData(
        primarySwatch: Colors.brown,
      ),
      home: const CostingScreen(),
    );
  }
}

class CostingScreen extends StatefulWidget {
  const CostingScreen({super.key});

  @override
  State<CostingScreen> createState() => _CostingScreenState();
}

class _CostingScreenState extends State<CostingScreen> {
  final ingredientController = TextEditingController();
  final priceController = TextEditingController();
  final laborController = TextEditingController();
  final overheadController = TextEditingController();

  List<String> ingredients = [];
  double totalCost = 0.0;
  double recommendedPrice = 0.0;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  void loadData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      ingredients = prefs.getStringList('ingredients') ?? [];
      totalCost = prefs.getDouble('totalCost') ?? 0.0;
      recommendedPrice = prefs.getDouble('recommendedPrice') ?? 0.0;
    });
  }

  void saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('ingredients', ingredients);
    await prefs.setDouble('totalCost', totalCost);
    await prefs.setDouble('recommendedPrice', recommendedPrice);
  }

  void addIngredient() {
    final name = ingredientController.text.trim();
    final price = double.tryParse(priceController.text) ?? 0.0;
    if (name.isNotEmpty && price > 0) {
      final labor = double.tryParse(laborController.text) ?? 0.0;
      final overhead = double.tryParse(overheadController.text) ?? 0.0;

      setState(() {
        ingredients.add('$name: \$$price');
        totalCost = price + labor + overhead;
        recommendedPrice = totalCost * 1.5; // 50% profit margin
      });
      ingredientController.clear();
      priceController.clear();
      laborController.clear();
      overheadController.clear();
      saveData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bakery Costing')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: ingredientController,
              decoration: const InputDecoration(labelText: 'Ingredient Name'),
            ),
            TextField(
              controller: priceController,
              decoration: const InputDecoration(labelText: 'Price (\$)'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: laborController,
              decoration: const InputDecoration(labelText: 'Labor Cost (\$)'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: overheadController,
              decoration: const InputDecoration(labelText: 'Overhead Cost (\$)'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: addIngredient,
              child: const Text('Add'),
            ),
            const SizedBox(height: 20),
            Text(
              'Total Cost: \$${totalCost.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              'Recommended Price: \$${recommendedPrice.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 18, color: Colors.green, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: ingredients.length,
              itemBuilder: (context, index) {
                return ListTile(title: Text(ingredients[index]));
              },
            ),
          ],
        ),
      ),
    );
  }
}
