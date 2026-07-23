import 'package:flutter/material.dart';
import '../models/medicine_model.dart';
import '../helpers/database_helper.dart';
import '../services/notification_service.dart';

class AddMedicineScreen extends StatefulWidget {
  const AddMedicineScreen({super.key});

  @override
  State<AddMedicineScreen> createState() => _AddMedicineScreenState();
}

class _AddMedicineScreenState extends State<AddMedicineScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _dosageController = TextEditingController();
  final _stockController = TextEditingController();

  TimeOfDay _selectedTime = TimeOfDay.now();

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  Future<void> _saveMedicine() async {
    if (_formKey.currentState!.validate()) {
      final id = DateTime.now().millisecondsSinceEpoch.toString();

      // 1. Simpan ke Database
      final newMedicine = Medicine(
        id: id,
        name: _nameController.text,
        dosage: _dosageController.text,
        stock: int.parse(_stockController.text),
      );

      await DatabaseHelper.instance.insertMedicine(newMedicine);

      // 2. Jadwalkan Notifikasi Pertama (Contoh: Hari ini di jam yang dipilih)
      final now = DateTime.now();
      var scheduledDateTime = DateTime(
        now.year,
        now.month,
        now.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );

      // Jika jam yang dipilih sudah lewat hari ini, jadwalkan untuk besok
      if (scheduledDateTime.isBefore(now)) {
        scheduledDateTime = scheduledDateTime.add(const Duration(days: 1));
      }

      await NotificationService().scheduleNotification(
        id: newMedicine.id.hashCode,
        title: 'Waktunya Minum Obat!',
        body: '${newMedicine.name} (${newMedicine.dosage})',
        scheduledTime: scheduledDateTime,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Obat & Jadwal Berhasil Disimpan!')),
        );
        Navigator.pop(context, true); // Kembali ke halaman utama
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Obat Baru'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nama Obat'),
                validator: (val) => val!.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _dosageController,
                decoration: const InputDecoration(labelText: 'Dosis (misal: 500mg / 1 Tablet)'),
                validator: (val) => val!.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _stockController,
                decoration: const InputDecoration(labelText: 'Jumlah Stok'),
                keyboardType: TextInputType.number,
                validator: (val) => val!.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 20),
              ListTile(
                title: Text("Jam Minum Obat: ${_selectedTime.format(context)}"),
                trailing: const Icon(Icons.access_time),
                onTap: () => _selectTime(context),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _saveMedicine,
                child: const Text('Simpan Jadwal Obat'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () async {
                  await NotificationService().showInstantNotification(
                    id: 999,
                    title: 'Tes Notifikasi CarePill',
                    body: 'Notifikasi berhasil dipanggil!',
                  );
                },
                child: const Text('Uji Notifikasi Langsung'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}