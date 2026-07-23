import 'package:flutter/material.dart';
import 'helpers/database_helper.dart';
import 'models/medicine_model.dart';
import 'screens/add_medicine_screen.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService().initNotification();
  await NotificationService().requestPermission();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CarePill',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Medicine> _medicines = [];

  @override
  void initState() {
    super.initState();
    _refreshMedicineList();
  }

  Future<void> _refreshMedicineList() async {
    final data = await DatabaseHelper.instance.getAllMedicines();
    setState(() {
      _medicines = data;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CarePill - Pengingat Obat'),
      ),
      body: _medicines.isEmpty
          ? const Center(child: Text('Belum ada data obat.'))
          : ListView.builder(
              itemCount: _medicines.length,
              itemBuilder: (context, index) {
                final med = _medicines[index];
                return ListTile(
                  leading: const Icon(Icons.medication),
                  title: Text(med.name),
                  subtitle: Text('Dosis: ${med.dosage} | Stok: ${med.stock}'),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddMedicineScreen()),
          );
          if (result == true) {
            _refreshMedicineList();
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}