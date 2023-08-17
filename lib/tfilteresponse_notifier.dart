import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class VehicleDetectionProvider extends ChangeNotifier {
  bool isVehicleFound = false;
  String result = "";
  String newLabel = "";
  String resultLabel = "";

  void updateRecognition(dynamic recognitions) {
    result = "";
    recognitions!.forEach((response) {
      isVehicleFound = true;
      resultLabel = response["label"];
      result += "Object: " +
          response["label"] +
          ", Confidence: " +
          (response["confidence"] as double).toStringAsFixed(2) +
          "\n";
    });
    if(resultLabel.compareTo(newLabel) != 0) {
      newLabel = resultLabel;
      isVehicleFound = resultLabel == "laptop";
      notifyListeners();
    }

  }
}