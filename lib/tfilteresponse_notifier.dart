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
      print("check ${ response}");
      isVehicleFound = true;
      resultLabel = response["label"];
      result += "Object: " +
          response["label"] +
          ", Confidence: " +
          (response["confidence"] as double).toStringAsFixed(2) +
          "\n";
    });
    print(result);
    // if(resultLabel.compareTo(newLabel) != 0) {
      newLabel = resultLabel;
      isVehicleFound = [
        "passenger car",
        "sports car",
        "streetcar",
        "freight car",
        "Cab",
        "Pickup",
        "limousine",
        "convertible",
        "Beach wagon",
        "police van",
        "moving van",
        "racer"
      ].contains(resultLabel);
      notifyListeners();
    // }

  }
}