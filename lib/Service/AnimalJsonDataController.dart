import 'dart:convert';
import 'package:get/get.dart';

class AnimalCounterController extends GetxController {
  final RxList<String> processedResults = <String>[].obs;
  final RxBool isProcessing = false.obs;

  final String jsonInput = '''
{
  "animals": [
    { "animal": "dog,cat,dog,cow" },
    { "animal": "cow,cat,cat" },
    { "animal": null },
    { "animal": "mouse,rat,rat,mouse" },
    { "animal": "cow,cat,cat" },
    { "animal": "" }
  ]
}
''';

  @override
  void onInit() {
    super.onInit();
    processAnimalData();
  }

  void processAnimalData() async {
    try {
      isProcessing.value = true;
      await Future.delayed(const Duration(milliseconds: 300));
      final Map<String, dynamic> data = json.decode(jsonInput);
      final List<dynamic> animals = data['animals'] ?? [];

      List<String> results = [];
      for (var animal in animals) {
        final String? animalString = animal['animal'];
        if (animalString == null || animalString.isEmpty) {
          continue;
        }
        final List<String> animalList = animalString
            .split(',')
            .map((animal) => animal.trim())
            .where((animal) => animal.isNotEmpty)
            .toList();

        if (animalList.isEmpty) continue;
        final Map<String, int> animalCounts = {};
        for (String animal in animalList) {
          animalCounts[animal] = (animalCounts[animal] ?? 0) + 1;
        }

        final List<String> outputParts = [];
        final sortedEntries = animalCounts.entries.toList()
          ..sort((a, b) {
            int countComparison = b.value.compareTo(a.value);
            if (countComparison != 0) return countComparison;
            return a.key.compareTo(b.key);
          });

        for (var entry in sortedEntries) {
          if (entry.value > 1) {
            outputParts.add('${entry.key}(${entry.value})');
          } else {
            outputParts.add(entry.key);
          }
        }

        if (outputParts.isNotEmpty) {
          results.add(outputParts.join(', '));
        }
      }

      processedResults.value = results;

      Get.printInfo(info: 'Expected Output:');
      for (String result in results) {
        Get.printInfo(info: result);
      }

    } catch (e) {
      print(e);
    } finally {
      isProcessing.value = false;
    }
  }
}