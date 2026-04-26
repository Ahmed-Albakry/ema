import 'dart:io';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'car_model.dart';

class ExcelService {
  // Select an Excel file and parse its contents
  Future<List<Car>?> pickAndParseExcelFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xls', 'xlsx'],
      );

      if (result != null) {
        String? filePath = result.files.single.path;
        if (filePath != null) {
          var bytes = File(filePath).readAsBytesSync();
          var excel = Excel.decodeBytes(bytes);

          List<Car> cars = [];

          for (var table in excel.tables.keys) {
            var sheet = excel.tables[table];
            if (sheet == null) continue;

            // Assuming the first row is headers (Name, Number, Price, Model)
            // We start reading from the second row
            for (var i = 1; i < sheet.maxRows; i++) {
              var row = sheet.row(i);
              if (row.isEmpty) continue;
              
              // Skip empty rows where all cells are null
              if (row.every((cell) => cell == null)) continue;

              String name = row.length > 0 ? row[0]?.value?.toString() ?? '' : '';
              String number = row.length > 1 ? row[1]?.value?.toString() ?? '' : '';
              
              double price = 0.0;
              if (row.length > 2) {
                var priceStr = row[2]?.value?.toString() ?? '0';
                price = double.tryParse(priceStr) ?? 0.0;
              }

              String modelYear = row.length > 3 ? row[3]?.value?.toString() ?? '' : '';

              cars.add(Car(
                id: '', // Will be assigned by Firestore
                name: name,
                number: number,
                price: price,
                modelYear: modelYear,
              ));
            }
          }

          return cars;
        }
      }
    } catch (e) {
      print('Error parsing Excel: $e');
    }
    return null; // Return null if user cancels or error occurs
  }
}
