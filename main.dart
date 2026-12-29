import 'package:flutter/material.dart';

// UNIT DATA

const lengthUnits = {
  'Metre (m)': 1.0,
  'Kilometre (km)': 1000.0,
  'Mile': 1609.344,
  'Centimetre (cm)': 0.01,
};

const weightUnits = {
  'Kilogram (kg)': 1.0,
  'Gram (g)': 0.001,
  'Pound (lb)': 0.45359237,
};

const temperatureUnits = ['Celsius (°C)', 'Fahrenheit (°F)', 'Kelvin (K)'];

// CONVERSION FUNCTIONS

double convertLinear(
  double value,
  String from,
  String to,
  Map<String, double> units,
) {
  double base = value * units[from]!;
  return base / units[to]!;
}

double convertTemperature(double value, String from, String to) {
  double celsius;

  if (from == 'Fahrenheit (°F)') {
    celsius = (value - 32) * 5 / 9;
  } else if (from == 'Kelvin (K)') {
    celsius = value - 273.15;
  } else {
    celsius = value;
  }

  if (to == 'Fahrenheit (°F)') {
    return celsius * 9 / 5 + 32;
  } else if (to == 'Kelvin (K)') {
    return celsius + 273.15;
  }

  return celsius;
}

// MAIN

void main() {
  assert(
    (convertLinear(1, 'Kilometre (km)', 'Metre (m)', lengthUnits) - 1000)
            .abs() <
        0.0001,
  );

  assert(
    (convertLinear(1, 'Kilogram (kg)', 'Gram (g)', weightUnits) - 1000).abs() <
        0.0001,
  );

  assert(
    (convertTemperature(100, 'Celsius (°C)', 'Fahrenheit (°F)') - 212).abs() <
        0.0001,
  );

  runApp(const MyApp());
}

// APPLICATION

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

// HOME PAGE

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Unit Converter'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 30),

            const Text(
              'Welcome!',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),

            const Text(
              'Choose a converter below.',
              style: TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 30),

            categoryCard(
              context,
              'Length Converter',
              Icons.straighten,
              'Length',
              lengthUnits.keys.toList(),
            ),

            categoryCard(
              context,
              'Weight Converter',
              Icons.monitor_weight,
              'Weight',
              weightUnits.keys.toList(),
            ),

            categoryCard(
              context,
              'Temperature Converter',
              Icons.thermostat,
              'Temperature',
              temperatureUnits,
            ),
          ],
        ),
      ),
    );
  }

  Widget categoryCard(
    BuildContext context,
    String title,
    IconData icon,
    String type,
    List<String> units,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 15),
      elevation: 3,

      child: ListTile(
        leading: Icon(icon, color: Colors.indigo, size: 30),

        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),

        trailing: const Icon(Icons.arrow_forward_ios),

        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  ConverterPage(title: title, type: type, units: units),
            ),
          );
        },
      ),
    );
  }
}

// CONVERTER PAGE

class ConverterPage extends StatefulWidget {
  final String title;
  final String type;
  final List<String> units;

  const ConverterPage({
    super.key,
    required this.title,
    required this.type,
    required this.units,
  });

  @override
  State<ConverterPage> createState() => _ConverterPageState();
}

class _ConverterPageState extends State<ConverterPage> {
  final controller = TextEditingController();

  late String fromUnit;
  late String toUnit;

  String result = '';
  String error = '';

  @override
  void initState() {
    super.initState();

    fromUnit = widget.units[0];
    toUnit = widget.units[1];
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  // CONVERT

  void calculate() {
    double? value = double.tryParse(controller.text);

    if (value == null || !value.isFinite) {
      setState(() {
        error = 'Please enter a valid number';
        result = '';
      });
      return;
    }

    double answer;

    if (widget.type == 'Length') {
      answer = convertLinear(value, fromUnit, toUnit, lengthUnits);
    } else if (widget.type == 'Weight') {
      answer = convertLinear(value, fromUnit, toUnit, weightUnits);
    } else {
      answer = convertTemperature(value, fromUnit, toUnit);
    }

    setState(() {
      error = '';
      result = answer.toStringAsFixed(4);
    });
  }

  // SWAP

  void swap() {
    setState(() {
      String temp = fromUnit;
      fromUnit = toUnit;
      toUnit = temp;
      result = '';
      error = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [
            const SizedBox(height: 30),

            const Icon(Icons.calculate, size: 70, color: Colors.indigo),

            const SizedBox(height: 25),

            const Text(
              'Enter Value',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: controller,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),

              decoration: const InputDecoration(
                labelText: 'Enter number',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.edit),
              ),
            ),

            const SizedBox(height: 25),

            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: fromUnit,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: 'From',
                    ),

                    items: widget.units.map((unit) {
                      return DropdownMenuItem(
                        value: unit,
                        child: Text(unit, overflow: TextOverflow.ellipsis),
                      );
                    }).toList(),

                    onChanged: (value) {
                      setState(() {
                        fromUnit = value!;
                        result = '';
                      });
                    },
                  ),
                ),

                IconButton(
                  onPressed: swap,
                  icon: const Icon(
                    Icons.swap_horiz,
                    size: 30,
                    color: Colors.indigo,
                  ),
                ),

                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: toUnit,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: 'To',
                    ),

                    items: widget.units.map((unit) {
                      return DropdownMenuItem(
                        value: unit,
                        child: Text(unit, overflow: TextOverflow.ellipsis),
                      );
                    }).toList(),

                    onChanged: (value) {
                      setState(() {
                        toUnit = value!;
                        result = '';
                      });
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: calculate,
                icon: const Icon(Icons.sync),
                label: const Text('CONVERT'),

                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(16),
                ),
              ),
            ),

            const SizedBox(height: 25),

            if (error.isNotEmpty)
              Text(
                error,
                style: const TextStyle(color: Colors.red, fontSize: 16),
              ),

            if (result.isNotEmpty)
              Card(
                color: Colors.indigo.shade50,
                child: SizedBox(
                  width: double.infinity,
                  child: Padding(
                    padding: const EdgeInsets.all(25),

                    child: Column(
                      children: [
                        const Text(
                          'Conversion Result',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 15),

                        Text(
                          '$result $toUnit',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 22,
                            color: Colors.indigo,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
