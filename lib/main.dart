import 'package:flutter/material.dart';
import 'package:obj_detection_app/HomePage.dart';
import 'package:camera/camera.dart';
import 'package:obj_detection_app/tfilteresponse_notifier.dart';
import 'package:provider/provider.dart';

late List<CameraDescription> cameras;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  cameras = await availableCameras();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Live Object Detection App',
      home:  ChangeNotifierProvider(
          create: (_) => VehicleDetectionProvider(),
          child: HomePage()
      ),
    );
  }
}
