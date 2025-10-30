import 'package:flutter/material.dart';

enum HeightType { cm, feetInch, meters }

enum WeightType { kg, lb }

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  HeightType heightType = HeightType.cm;
  WeightType weightType = WeightType.kg;

  final TextEditingController kgCtr = TextEditingController();
  final TextEditingController cmCtr = TextEditingController();
  final TextEditingController feetCtr = TextEditingController();
  final TextEditingController inchCtr = TextEditingController();
  final TextEditingController poundCtr = TextEditingController();
  final TextEditingController mCtr = TextEditingController();

  String bmiresult = '';
  String? category;
  Color catagoryColor = Colors.black;
  String healthrisk = '';

  healthRiskResult(String category) {
    switch (category) {
      case "Very severely underweight":
        return 'Malnutrition risk';
      case "Severely underweight":
        return 'Malnutrition risk';
      case "Underweight":
        return 'Malnutrition risk';
      case "Normal (healthy)":
        return 'Low risk';
      case "Overweight":
        return 'Enhanced risk';
      case "Moderately obese":
        return 'Medium risk';
      case "Severely obese":
        return 'High risk';
      case "Very severely obese":
        return 'Very high risk';
      case "Obese class III":
        return 'Extremely high risk';
      default:
        return;
    }
  }

  Color catagoryColors(String category) {
    switch (category) {
      case "Very severely underweight":
        return Colors.red;
      case "Severely underweight":
        return Colors.blueAccent;
      case "Underweight":
        return Colors.blue;
      case "Normal (healthy)":
        return Colors.green;
      case "Overweight":
        return Colors.orange;
      case "Moderately obese":
        return Colors.orange;
      case "Severely obese":
        return Colors.orange;
      case "Very severely obese":
        return Colors.red;
      case "Obese class III":
        return Colors.red;
      default:
        return Colors.black;
    }
  }

  categoryResult(double bmi) {
    if (bmi < 15) return 'Very severely underweight';
    if (bmi < 15.9) return 'Severely underweight';
    if (bmi < 18.4) return 'Underweight';
    if (bmi < 24.9) return 'Normal (healthy)';
    if (bmi < 29.9) return 'Overweight';
    if (bmi < 34.9) return 'Moderately obese';
    if (bmi < 39.9) return 'Severely obese';
    if (bmi < 40) return 'Very severely obese';
    return 'Obese class III';
  }

  @override
  void dispose() {
    kgCtr.dispose();
    cmCtr.dispose();
    feetCtr.dispose();
    inchCtr.dispose();
    poundCtr.dispose();
    mCtr.dispose();
    super.dispose();
  }

  double? meters() {
    final m = double.tryParse(mCtr.text.trim());
    if (m == null || m <= 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Invalid height in Meters')));
      return null;
    }
    return m;
  }

  double? cmToM() {
    final cm = double.tryParse(cmCtr.text.trim());
    if (cm == null || cm <= 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Invalid height in CM')));
      return null;
    }
    return cm / 100.0;
  }

  double? feetInchToM() {
    final feet = double.tryParse(feetCtr.text.trim());
    final inch = double.tryParse(inchCtr.text.trim());

    if (feet == null || inch == null || feet < 0 || inch < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid input for feet or inch')),
      );
      return null;
    }

    final totalInch = feet * 12 + inch;
    if (totalInch <= 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Invalid height value')));
      return null;
    }
    return totalInch * 0.0254;
  }

  double? poundsToKg() {
    final pound = double.tryParse(poundCtr.text.trim());
    if (pound == null || pound <= 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Invalid weight in Pounds')));
      return null;
    }
    return pound * 0.45359237; // 1 lb = 0.45359237 kg
  }

  void calculator() {
    double? weightKg;
    if (weightType == WeightType.kg) {
      final kg = double.tryParse(kgCtr.text.trim());
      if (kg == null || kg <= 0) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Invalid weight in KG')));
        return;
      }
      weightKg = kg;
    } else {
      weightKg = poundsToKg();
      if (weightKg == null) return; // snackbar shown inside poundsToKg
    }

    // final m = heightType == HeightType.cm ? cmToM() : feetInchToM();
    double? m;
    switch (heightType) {
      case HeightType.cm:
        m = cmToM();
        break;
      case HeightType.feetInch:
        m = feetInchToM();
        break;
      case HeightType.meters:
        m = meters();
        break;
    }
    if (m == null) return; // snackbar already shown in conversion functions

    final bmi = weightKg / (m * m);
    final cat = categoryResult(bmi);
    final risk = healthRiskResult(cat);

    setState(() {
      bmiresult = bmi.toStringAsFixed(2);
      category = cat;
      catagoryColor = catagoryColors(cat);
      healthrisk = risk;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[300],
      appBar: AppBar(
        backgroundColor: Colors.grey[300],
        title: Center(child: const Text('BMI Calculator')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          const Text(
            'Weight Unit',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          SegmentedButton<WeightType>(
            segments: [
              ButtonSegment(value: WeightType.kg, label: Text('Kg')),
              ButtonSegment(value: WeightType.lb, label: Text('Pounds')),
            ],
            selected: {weightType},
            onSelectionChanged: (value) =>
                setState(() => weightType = value.first),
          ),
          const SizedBox(height: 20),
          if (weightType == WeightType.kg) ...[
            TextFormField(
              controller: kgCtr,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                label: Text('Weight (KG)'),
                border: OutlineInputBorder(),
              ),
            ),
          ] else ...[
            TextFormField(
              controller: poundCtr,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                label: Text('Weight (Pound)'),
                border: OutlineInputBorder(),
              ),
            ),
          ],

          const SizedBox(height: 20),
          const Text(
            'Height Unit',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          SegmentedButton<HeightType>(
            segments: const [
              ButtonSegment<HeightType>(
                value: HeightType.cm,
                label: Text('C.M'),
              ),
              ButtonSegment<HeightType>(
                value: HeightType.feetInch,
                enabled: true,
                label: Text('Feet/Inch'),
              ),
              ButtonSegment<HeightType>(
                value: HeightType.meters,
                enabled: true,
                label: Text('Meters'),
              ),
            ],
            selected: {heightType},
            onSelectionChanged: (value) =>
                setState(() => heightType = value.last),
          ),
          const SizedBox(height: 20),
          if (heightType == HeightType.cm) ...[
            TextFormField(
              controller: cmCtr,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                label: Text('Height (CM)'),
                border: OutlineInputBorder(),
              ),
            ),
          ] else if (heightType == HeightType.feetInch) ...[
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: feetCtr,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      label: Text(" Feet (')"),
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: inchCtr,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      label: Text('Inch (")'),
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
          ] else ...[
            TextFormField(
              controller: mCtr,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                label: Text('Meters (M)'),
                border: OutlineInputBorder(),
              ),
            ),
          ],
          const SizedBox(height: 10),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo),
            onPressed: calculator,
            child: const Text(
              'Show Result',
              style: TextStyle(color: Colors.white),
            ),
          ),
          const SizedBox(height: 20),
          Text('Result: $bmiresult'),
          const SizedBox(height: 12),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: 'Category Result:'),
                TextSpan(text: ' '),
                TextSpan(
                  text: '$category',
                  style: TextStyle(color: catagoryColor),
                ),
              ],
            ),
          ),
          SizedBox(height: 20),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: 'Health Risk'),
                TextSpan(
                  text: ' $healthrisk',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
