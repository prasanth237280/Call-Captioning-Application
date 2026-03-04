import 'package:flutter/material.dart';
import '../widgets/nagish_header.dart';

class AccessibilityOptionsPage extends StatefulWidget {
  @override
  State<AccessibilityOptionsPage> createState() => _AccessibilityOptionsPageState();
}

class _AccessibilityOptionsPageState extends State<AccessibilityOptionsPage> {
  bool highContrast = false;
  bool largeText = false;
  bool voiceAssistance = false;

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
                          'Customize your accessibility preferences.',
                          style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                        ),
                        SizedBox(height: 16),
                        SwitchListTile(
                          title: Text('High Contrast Mode'),
                          value: highContrast,
                          onChanged: (val) {
                            setState(() => highContrast = val);
                            // TODO: Handle high contrast toggle
                          },
                        ),
                        SwitchListTile(
                          title: Text('Large Text'),
                          value: largeText,
                          onChanged: (val) {
                            setState(() => largeText = val);
                            // TODO: Handle large text toggle
                          },
                        ),
                        SwitchListTile(
                          title: Text('Voice Assistance'),
                          value: voiceAssistance,
                          onChanged: (val) {
                            setState(() => voiceAssistance = val);
                            // TODO: Handle voice assistance toggle
                          },
                        ),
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
