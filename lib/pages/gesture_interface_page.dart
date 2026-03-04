
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_tts/flutter_tts.dart';
import 'dart:convert';
import '../widgets/nagish_header.dart';


import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import '../widgets/nagish_header.dart';

class GestureInterfacePage extends StatefulWidget {
  @override
  _GestureInterfacePageState createState() => _GestureInterfacePageState();
}


class _GestureInterfacePageState extends State<GestureInterfacePage> {
  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  bool _cameraInitialized = false;
  bool _loading = false;
  String _result = '';
  final FlutterTts _flutterTts = FlutterTts();
  bool _realTime = false;
  Future<void>? _realTimeTask;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  void _startRealTimeDetection() {
    _realTime = true;
    _runRealTimeDetection();
    setState(() {});
  }

  void _stopRealTimeDetection() {
    _realTime = false;
    setState(() {});
  }

  void _runRealTimeDetection() async {
    while (_realTime && mounted) {
      await _captureAndSendFrame(auto: true);
      await Future.delayed(Duration(seconds: 2));
    }
  }

  Future<void> _initCamera() async {
    _cameras = await availableCameras();
    if (_cameras != null && _cameras!.isNotEmpty) {
      _cameraController = CameraController(_cameras![0], ResolutionPreset.medium);
      await _cameraController!.initialize();
      setState(() {
        _cameraInitialized = true;
      });
    }
  }

  Future<void> _captureAndSendFrame({bool auto = false}) async {
    if (!_cameraInitialized || _cameraController == null || _loading) return;
    setState(() { _loading = true; if (!auto) _result = ''; });
    try {
      final image = await _cameraController!.takePicture();
      final bytes = await image.readAsBytes();
      final uri = Uri.parse('http://172.16.4.252:8000/gesture/recognize');
      final request = http.MultipartRequest('POST', uri)
        ..files.add(http.MultipartFile.fromBytes('file', bytes, filename: 'frame.jpg'));
      final response = await request.send();
      final respStr = await response.stream.bytesToString();
      if (response.statusCode == 200) {
        final data = jsonDecode(respStr);
        setState(() { _result = 'Gesture: ${data['gesture']}\nConfidence: ${data['confidence']}'; });
        await _flutterTts.speak('Detected gesture is ${data['gesture']}');
      } else {
        setState(() { _result = 'Error: $respStr'; });
      }
    } catch (e) {
      setState(() { _result = 'Error: $e'; });
    }
    setState(() { _loading = false; });
  }

  @override
  void dispose() {
    _realTime = false;
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final isPortrait = mediaQuery.orientation == Orientation.portrait;
    final horizontalPadding = mediaQuery.size.width * 0.04;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding > 16 ? horizontalPadding : 8,
              vertical: isPortrait ? 16 : 8,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Expanded(child: Container()),
                  ],
                ),
                NagishHeader(context: context, showProfileIcon: false),
                SizedBox(height: 8),
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Hand Gesture Recognition & Voice Assistance',
                          style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                        ),
                        SizedBox(height: 16),
                        Container(
                          height: 180,
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: _cameraInitialized && _cameraController != null
                                ? CameraPreview(_cameraController!)
                                : CircularProgressIndicator(),
                          ),
                        ),
                        SizedBox(height: 24),
                        Text(
                          'This interface will allow blind users to interact with the app using hand gestures and receive audio feedback.',
                          style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                        ),
                        SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: _loading ? null : _captureAndSendFrame,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.grey[900],
                                  padding: EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(32),
                                  ),
                                ),
                                child: Text(
                                  _loading ? 'Processing...' : 'Detect Gesture',
                                  style: TextStyle(fontSize: 18),
                                ),
                              ),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: _realTime ? _stopRealTimeDetection : _startRealTimeDetection,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _realTime ? Colors.red[700] : Colors.green[700],
                                  padding: EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(32),
                                  ),
                                ),
                                child: Text(
                                  _realTime ? 'Stop Real-Time' : 'Start Real-Time',
                                  style: TextStyle(fontSize: 18),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 24),
                        Container(
                          height: 80,
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Text(
                              _result.isEmpty ? 'Result will appear here...' : _result,
                              style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
