// import 'dart:html';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:obj_detection_app/main.dart';
import 'package:obj_detection_app/tfilteresponse_notifier.dart';
import 'package:provider/provider.dart';
import 'package:tflite/tflite.dart';
import 'package:dio/dio.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String result = "";
  CameraController? cameraController;
  CameraImage? imgCamera;
  bool isCameraInitialized = false;
  bool startedStream = false;
  final dio = Dio();

  loadModel() async {
    await Tflite.loadModel(
      model: "assets/mobilenet_v1_1.0_224.tflite",
     labels: "assets/mobilenet_v1_1.0_224.txt",
    );
  }

  Future<void> initCamera() async
  {
    cameraController = CameraController(cameras[0], ResolutionPreset.medium);
    await cameraController!.initialize();
    if (!mounted) return;
    setState(() {
      isCameraInitialized = true;
    });
  }

  runModelOnStreamFrames(VehicleDetectionProvider provider) async {
    print("image camera is null, ${ imgCamera == null}");
      var recognitions = await Tflite.runModelOnFrame(
        bytesList: imgCamera!.planes.map((plane) {
          return plane.bytes;
        }).toList(),
        imageHeight: imgCamera!.height,
        imageWidth: imgCamera!.width,
        imageMean: 127.5,
        imageStd: 127.5,
        rotation: 90,
        numResults: 1,
        threshold: 0.5,
        asynch: true,
      );
    provider.updateRecognition(recognitions);
  }



  void getHttp() async {
    final response = await dio.get('https://meowing-foremost-pencil.glitch.me/checkheader');
    print(response);
  }

  @override
  void initState() {
    super.initState();
    loadModel();
    initCamera();
    getHttp();
  }

  @override
  void dispose() async {
    super.dispose();
    await Tflite.close();
    cameraController?.dispose();
  }



  @override
  Widget build(BuildContext context) {
    VehicleDetectionProvider provider = Provider.of<VehicleDetectionProvider>(context, listen: true);
    if(isCameraInitialized & !startedStream) {
      print(" i am called");
      cameraController!.startImageStream((image) => {
        imgCamera = image,
        startedStream = true,
        runModelOnStreamFrames(provider),
      });
    }
    return MaterialApp(
      home: SafeArea(
        child: Scaffold(
          appBar: AppBar(
            title: Text("XA Group Vehicle detection"),
            backgroundColor: Colors.black,
          ),
          body: Column(
            children: [
              Expanded(
                flex: 1,
                child: Container(
                  height: MediaQuery.of(context).size.height,
                  width: MediaQuery.of(context).size.width,
                  child: !cameraController!.value.isInitialized
                      ? Container(
                          height: 270,
                          width: 600,
                          child: IconButton(
                            icon: Icon(Icons.photo_camera_front),
                            color: Colors.blueAccent,
                            onPressed: (){
                              initCamera();
                            },
                          ),
                        )
                      : AspectRatio(
                          aspectRatio: cameraController!.value.aspectRatio,
                          child: CameraPreview(cameraController!),
                        ),
                  decoration: BoxDecoration(
                      border: Border.all(
                          color:provider.isVehicleFound
                              ? Colors.green
                              : Colors.red,
                          width: 3),
                      shape: BoxShape.rectangle),
                ),
              ),
              Container(
                height: 50,
                margin: EdgeInsets.only(top: 16.0),
                child: Text(provider.result,
                    style: TextStyle(
                      backgroundColor: Color(0xff0E4985),
                      fontSize: 16.0,
                      color: Colors.black,
                    )),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
