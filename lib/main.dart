import 'package:flutter/material.dart';

void main() {
  runApp(const BakeryCostingApp());
}

class BakeryCostingApp extends StatelessWidget {
  const BakeryCostingApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Premium Black & Beige color theme
    const Color primaryBeige = Color(0xFFD8C3A5);
    const Color lightBeige = Color(0xFFF5EFE6);
    const Color accentGoldBeige = Color(0xFFC5A880);
    const Color richBlack = Color(0xFF121212);
    const Color charcoalSurface = Color(0xFF1E1D1B);
    const Color cardSurface = Color(0xFF262421);

    return MaterialApp(
      title: 'Bakery Costing App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: richBlack,
        primaryColor: primaryBeige,
        colorScheme: const ColorScheme.dark(
          primary: primaryBeige,
          secondary: accentGoldBeige,
          surface: charcoalSurface,
          onPrimary: richBlack,
          onSecondary: richBlack,
          onSurface: lightBeige,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: richBlack,
          foregroundColor: primaryBeige,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: primaryBeige,
            fontSize: 20,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        cardTheme: CardThemeData(
          color: cardSurface,
          elevation: 4,
          shadowColor: Colors.black54,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: primaryBeige.withValues(alpha: 0.2), width: 1),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: richBlack.withValues(alpha: 0.6),
          labelStyle: TextStyle(color: lightBeige.withValues(alpha: 0.8)),
          hintStyle: TextStyle(color: lightBeige.withValues(alpha: 0.4)),
          prefixStyle: const TextStyle(color: primaryBeige, fontWeight: FontWeight.bold),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: primaryBeige.withValues(alpha: 0.3)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: primaryBeige.withValues(alpha: 0.25)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: primaryBeige, width: 1.5),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryBeige,
            foregroundColor: richBlack,
            textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
      home: const CostCalculatorScreen(),
    );
  }
}

class Ingredient {
  String name;
  double packPrice;
  double packSize;
  String packUnit; // 'kg', 'g', 'L', 'ml', 'pcs'
  double usedQty;
  String usedUnit;

  Ingredient({
    required this.name,
    required this.packPrice,
    required this.packSize,
    required this.packUnit,
    required this.usedQty,
    required this.usedUnit,
  });

  double _toBase(double value, String unit) {
    if (unit == 'kg' || unit == 'L') return value * 1000;
    return value;
  }

  double get cost {
    final double basePack = _toBase(packSize, packUnit);
    if (basePack <= 0) return 0;
    final double baseUsed = _toBase(usedQty, usedUnit);
    return (packPrice / basePack) * baseUsed;
  }
}

class CostCalculatorScreen extends StatefulWidget {
  const CostCalculatorScreen({super.key});

  @override
  State<CostCalculatorScreen> createState() => _CostCalculatorScreenState();
}

class _CostCalculatorScreenState extends State<CostCalculatorScreen> {
  final TextEditingController _productNameController = TextEditingController();
  final TextEditingController _yieldController = TextEditingController(text: '12');
  final TextEditingController _marginController = TextEditingController(text: '40');

  // Optional Overhead Controllers
  final TextEditingController _gasElectricityController = TextEditingController();
  final TextEditingController _packingController = TextEditingController();
  final TextEditingController _labourController = TextEditingController();
  final TextEditingController _otherCostController = TextEditingController();

  bool _includeOverheads = false;

  final List<Ingredient> _ingredients = [
    Ingredient(
      name: 'Maida (All-Purpose Flour)',
      packPrice: 50,
      packSize: 1,
      packUnit: 'kg',
      usedQty: 500,
      usedUnit: 'g',
    ),
    Ingredient(
      name: 'Sugar',
      packPrice: 45,
      packSize: 1,
      packUnit: 'kg',
      usedQty: 250,
      usedUnit: 'g',
    ),
  ];

  double _parseOptional(TextEditingController controller) {
    final text = controller.text.trim();
    if (text.isEmpty) return 0.0;
    return double.tryParse(text) ?? 0.0;
  }

  double get _totalIngredientCost {
    return _ingredients.fold(0.0, (sum, item) => sum + item.cost);
  }

  double get _totalOverheadCost {
    if (!_includeOverheads) return 0.0;
    return _parseOptional(_gasElectricityController) +
        _parseOptional(_packingController) +
        _parseOptional(_labourController) +
        _parseOptional(_otherCostController);
  }

  double get _totalBatchCost => _totalIngredientCost + _totalOverheadCost;

  int get _batchYield {
    final parsed = int.tryParse(_yieldController.text.trim());
    return (parsed != null && parsed > 0) ? parsed : 1;
  }

  double get _profitMarginPercent => _parseOptional(_marginController);

  double get _costPerUnit => _totalBatchCost / _batchYield;

  double get _sellingPricePerUnit =>
      _costPerUnit * (1 + (_profitMarginPercent / 100));

  double get _profitPerUnit => _sellingPricePerUnit - _costPerUnit;

  void _showAddIngredientDialog() {
    final nameCtrl = TextEditingController();
    final packPriceCtrl = TextEditingController();
    final packSizeCtrl = TextEditingController();
    final usedQtyCtrl = TextEditingController();
    String packUnit = 'kg';
    String usedUnit = 'g';

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            List<String> compatibleUnits(String pUnit) {
              if (pUnit == 'kg' || pUnit == 'g') return ['g', 'kg'];
              if (pUnit == 'L' || pUnit == 'ml') return ['ml', 'L'];
              return ['pcs'];
            }

            return AlertDialog(
              backgroundColor: const Color(0xFF262421),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Color(0xFFD8C3A5), width: 1),
              ),
              title: const Text(
                'Add Ingredient',
                style: TextStyle(color: Color(0xFFD8C3A5), fontWeight: FontWeight.bold),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(labelText: 'Ingredient Name'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: packPriceCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'Total Pack Price (₹)'),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: packSizeCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(labelText: 'Pack Size'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: packUnit,
                            dropdownColor: const Color(0xFF1E1D1B),
                            items: ['kg', 'g', 'L', 'ml', 'pcs']
                                .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                                .toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setDialogState(() {
                                  packUnit = val;
                                  usedUnit = compatibleUnits(val).first;
                                });
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: usedQtyCtrl,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(labelText: 'Used Quantity'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: usedUnit,
                            dropdownColor: const Color(0xFF1E1D1B),
                            items: compatibleUnits(packUnit)
                                .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                                .toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setDialogState(() => usedUnit = val);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel', style: TextStyle(color: Color(0xFFF5EFE6))),
                ),
                ElevatedButton(
                  onPressed: () {
                    final name = nameCtrl.text.trim();
                    final price = double.tryParse(packPriceCtrl.text.trim()) ?? 0;
                    final size = double.tryParse(packSizeCtrl.text.trim()) ?? 0;
                    final used = double.tryParse(usedQtyCtrl.text.trim()) ?? 0;

                    if (name.isEmpty || price <= 0 || size <= 0 || used <= 0) {
                      return;
                    }

                    setState(() {
                      _ingredients.add(Ingredient(
                        name: name,
                        packPrice: price,
                        packSize: size,
                        packUnit: packUnit,
                        usedQty: used,
                        usedUnit: usedUnit,
                      ));
                    });
                    Navigator.pop(ctx);
                  },
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _productNameController.dispose();
    _yieldController.dispose();
    _marginController.dispose();
    _gasElectricityController.dispose();
    _packingController.dispose();
    _labourController.dispose();
    _otherCostController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryBeige = Color(0xFFD8C3A5);
    const Color lightBeige = Color(0xFFF5EFE6);
    const Color richBlack = Color(0xFF121212);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bakery Costing Calculator'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Product Details',
                      style: TextStyle(
                        color: primaryBeige,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _productNameController,
                      decoration: const InputDecoration(
                        labelText: 'Product Name (e.g., Cupcake)',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _yieldController,
                            keyboardType: TextInputType.number,
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration(
                              labelText: 'Total Yield (Units)',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _marginController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration(
                              labelText: 'Profit Margin (%)',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Ingredients (Required)',
                          style: TextStyle(
                            color: primaryBeige,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '₹${_totalIngredientCost.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: primaryBeige,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (_ingredients.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          'No ingredients added yet. Tap the button below to add.',
                          style: TextStyle(color: lightBeige.withValues(alpha: 0.6)),
                        ),
                      )
                    else
                      ..._ingredients.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final item = entry.value;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: richBlack.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: primaryBeige.withValues(alpha: 0.15)),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.name,
                                      style: const TextStyle(
                                        color: lightBeige,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 15,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${item.usedQty} ${item.usedUnit} (₹${item.packPrice}/${item.packSize}${item.packUnit})',
                                      style: TextStyle(
                                        color: lightBeige.withValues(alpha: 0.6),
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '₹${item.cost.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  color: primaryBeige,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              IconButton(
                                icon: Icon(Icons.delete_outline,
                                    color: lightBeige.withValues(alpha: 0.6), size: 20),
                                onPressed: () {
                                  setState(() => _ingredients.removeAt(idx));
                                },
                              ),
                            ],
                          ),
                        );
                      }),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _showAddIngredientDialog,
                        icon: const Icon(Icons.add),
                        label: const Text('Add Ingredient'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Additional Overheads (Optional)',
                                style: TextStyle(
                                  color: primaryBeige,
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _includeOverheads
                                    ? 'Blank fields default to ₹0.00'
                                    : 'Calculating ingredient cost only',
                                style: TextStyle(
                                  color: lightBeige.withValues(alpha: 0.65),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: _includeOverheads,
                          activeColor: richBlack,
                          activeTrackColor: primaryBeige,
                          onChanged: (val) {
                            setState(() => _includeOverheads = val);
                          },
                        ),
                      ],
                    ),
                    if (_includeOverheads) ...[
                      const SizedBox(height: 14),
                      TextField(
                        controller: _gasElectricityController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          labelText: 'Gas / Electricity Cost (₹) - Optional',
                          hintText: '0.00',
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _packingController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          labelText: 'Packaging Cost (₹) - Optional',
                          hintText: '0.00',
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _labourController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          labelText: 'Labour Cost (₹) - Optional',
                          hintText: '0.00',
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _otherCostController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          labelText: 'Other Expenses (₹) - Optional',
                          hintText: '0.00',
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2B2722), Color(0xFF1A1816)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: primaryBeige, width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Cost & Pricing Summary',
                    style: TextStyle(
                      color: primaryBeige,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Divider(color: Color(0x44D8C3A5), height: 22),
                  _summaryRow('Ingredient Cost:', '₹${_totalIngredientCost.toStringAsFixed(2)}'),
                  if (_includeOverheads)
                    _summaryRow('Overhead Cost:', '₹${_totalOverheadCost.toStringAsFixed(2)}'),
                  _summaryRow('Total Batch Cost:', '₹${_totalBatchCost.toStringAsFixed(2)}',
                      isBold: true),
                  const Divider(color: Color(0x44D8C3A5), height: 22),
                  _summaryRow('Cost per Unit:', '₹${_costPerUnit.toStringAsFixed(2)}'),
                  _summaryRow('Profit per Unit:', '₹${_profitPerUnit.toStringAsFixed(2)}'),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: primaryBeige,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Selling Price (1 Unit):',
                          style: TextStyle(
                            color: richBlack,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          '₹${_sellingPricePerUnit.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: richBlack,
                            fontWeight: FontWeight.w900,
                            fontSize: 22,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool isBold = false}) {
    const Color primaryBeige = Color(0xFFD8C3A5);
    const Color lightBeige = Color(0xFFF5EFE6);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: lightBeige.withValues(alpha: isBold ? 1.0 : 0.85),
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontSize: 15,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: isBold ? primaryBeige : lightBeige,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}
