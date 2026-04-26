import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'car_model.dart';
import 'firebase_service.dart';
import 'excel_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (e) {
    print('Firebase initialization error: $e');
    // If Firebase options are missing, this will fail.
    // The user needs to configure Firebase using flutterfire configure.
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'إدارة السيارات',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
        fontFamily: 'Cairo', // Assuming an Arabic font if available, fallback to default
      ),
      home: const CarListScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class CarListScreen extends StatefulWidget {
  const CarListScreen({super.key});

  @override
  State<CarListScreen> createState() => _CarListScreenState();
}

class _CarListScreenState extends State<CarListScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  final ExcelService _excelService = ExcelService();

  List<Car> _cars = [];
  bool _isLoading = false;

  final TextEditingController _filterController = TextEditingController();

  // 1. Read Excel and Upload to Firebase
  Future<void> _uploadExcel() async {
    setState(() {
      _isLoading = true;
    });

    try {
      List<Car>? extractedCars = await _excelService.pickAndParseExcelFile();
      if (extractedCars != null && extractedCars.isNotEmpty) {
        await _firebaseService.uploadCars(extractedCars);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم رفع البيانات بنجاح!')),
        );
        _fetchAllCars(); // Refresh list after upload
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('لم يتم العثور على بيانات أو تم الإلغاء')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // 2. Fetch All Cars from Firebase
  Future<void> _fetchAllCars() async {
    setState(() {
      _isLoading = true;
    });

    try {
      List<Car> cars = await _firebaseService.fetchAllCars();
      setState(() {
        _cars = cars;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ أثناء جلب البيانات: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // 3. Fetch Filtered Cars from Firebase directly
  Future<void> _fetchFilteredCars() async {
    String modelFilter = _filterController.text.trim();
    if (modelFilter.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء إدخال موديل للبحث عنه')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      List<Car> filteredCars =
          await _firebaseService.fetchFilteredCars(modelFilter);
      setState(() {
        _cars = filteredCars;
      });
      
      if (filteredCars.isEmpty) {
         ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('لا توجد سيارات بهذا الموديل')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ أثناء الفلترة: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    // Try fetching cars initially
    _fetchAllCars();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('نظام إدارة السيارات', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Action Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : _uploadExcel,
                  icon: const Icon(Icons.upload_file),
                  label: const Text('رفع إكسل'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : _fetchAllCars,
                  icon: const Icon(Icons.cloud_download),
                  label: const Text('عرض الكل'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Filter Section
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _filterController,
                    decoration: InputDecoration(
                      hintText: 'أدخل الموديل للفلترة (مثال: 2020)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: _isLoading ? null : _fetchFilteredCars,
                  icon: const Icon(Icons.search),
                  tooltip: 'فلترة',
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            // Data List
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _cars.isEmpty
                      ? const Center(
                          child: Text(
                            'لا توجد بيانات للعرض.\nقم برفع ملف الإكسل أو جلب البيانات.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                        )
                      : ListView.builder(
                          itemCount: _cars.length,
                          itemBuilder: (context, index) {
                            final car = _cars[index];
                            return Card(
                              elevation: 2,
                              margin: const EdgeInsets.symmetric(vertical: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                                  child: const Icon(Icons.directions_car, color: Colors.teal),
                                ),
                                title: Text(
                                  car.name,
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                subtitle: Text(
                                  'الرقم: ${car.number} | الموديل: ${car.modelYear}',
                                ),
                                trailing: Text(
                                  '\$${car.price.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    color: Colors.green,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _filterController.dispose();
    super.dispose();
  }
}
