import 'dart:io';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';

class ExcelService {
  static Future<List<String>> pickAndParseStudents() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'xls'],
      );

      if (result != null && result.files.single.path != null) {
        var file = File(result.files.single.path!);
        var bytes = file.readAsBytesSync();
        var excel = Excel.decodeBytes(bytes);

        List<String> studentNames = [];
        
        // Assume names are in the first column of the first sheet
        for (var table in excel.tables.keys) {
          var sheet = excel.tables[table]!;
          for (var row in sheet.rows) {
            if (row.isNotEmpty && row[0] != null) {
              var name = row[0]!.value.toString().trim();
              if (name.isNotEmpty && name.toLowerCase() != 'name' && name.toLowerCase() != 'student name') {
                studentNames.add(name);
              }
            }
          }
          // Only process first sheet for simplicity
          break;
        }
        return studentNames;
      }
    } catch (e) {
      print('Error parsing excel: $e');
    }
    return [];
  }
}
