import 'package:flutter/material.dart';
import '../widgets/nagish_header.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class CallCaptioningPage extends StatefulWidget {
  @override
  _CallCaptioningPageState createState() => _CallCaptioningPageState();
}

class _CallCaptioningPageState extends State<CallCaptioningPage> {
  stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  String _transcript = '';
  String caption = '';
  String selectedLanguage = 'hi'; // Default to Hindi
  bool loading = false;

  Future<void> startListening() async {
    bool available = await _speech.initialize();
    if (available) {
      setState(() => _isListening = true);
      _speech.listen(
        onResult: (result) {
          setState(() {
            _transcript = result.recognizedWords;
          });
          getCaption(_transcript);
        },
        listenMode: stt.ListenMode.dictation,
      );
    }
  }

  void stopListening() {
    _speech.stop();
    setState(() => _isListening = false);
  }

  Future<void> getCaption(String text) async {
    setState(() { loading = true; });
  final url = Uri.parse('http://10.246.115.249:8000/caption');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'text': text,
        'language': selectedLanguage,
      }),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      setState(() { caption = data['caption'] ?? ''; });
    } else {
      setState(() { caption = 'Error: ${response.body}'; });
    }
    setState(() { loading = false; });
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
                      children: [
                        Text(
                          'Real-time Call Captioning',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.red[400],
                          ),
                        ),
                        SizedBox(height: 12),
                        Text(
                          'See your call captions here as you speak.',
                          style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                        ),
                        SizedBox(height: 24),
                        Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text('Live Transcript:', style: TextStyle(fontWeight: FontWeight.bold)),
                              SizedBox(height: 8),
                              Container(
                                height: 60,
                                padding: EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: SingleChildScrollView(
                                  child: Text(_transcript.isEmpty ? 'Speak to start...' : _transcript),
                                ),
                              ),
                              SizedBox(height: 8),
                              Row(
                                children: [
                                  ElevatedButton.icon(
                                    icon: Icon(_isListening ? Icons.mic_off : Icons.mic),
                                    label: Text(_isListening ? 'Stop Listening' : 'Start Listening'),
                                    onPressed: _isListening ? stopListening : startListening,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 16),
                        Row(
                          children: [
                            Text('Language: ', style: TextStyle(fontSize: 16)),
                            SizedBox(width: 8),
                            DropdownButton<String>(
                              value: selectedLanguage,
                              items: [
                                DropdownMenuItem(value: 'hi', child: Text('Hindi')),
                                DropdownMenuItem(value: 'ta', child: Text('Tamil')),
                                DropdownMenuItem(value: 'te', child: Text('Telugu')),
                                DropdownMenuItem(value: 'kn', child: Text('Kannada')),
                                DropdownMenuItem(value: 'ml', child: Text('Malayalam')),
                                DropdownMenuItem(value: 'gu', child: Text('Gujarati')),
                                DropdownMenuItem(value: 'mr', child: Text('Marathi')),
                                DropdownMenuItem(value: 'bn', child: Text('Bengali')),
                              ],
                              onChanged: (val) {
                                setState(() { selectedLanguage = val ?? 'hi'; });
                              },
                            ),
                          ],
                        ),
                        SizedBox(height: 24),
                        Container(
                          height: 120,
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: loading
                                ? CircularProgressIndicator()
                                : Text(
                                    caption.isEmpty ? 'Caption will appear here...' : caption,
                                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                                  ),
                          ),
                        ),
                        SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 4),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
