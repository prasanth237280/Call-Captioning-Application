import 'package:flutter/material.dart';
import '../widgets/nagish_header.dart';

class PersonalDictionaryPage extends StatelessWidget {
  final TextEditingController wordController = TextEditingController();
  final List<String> words = [
    'Namaste',
    'Aadhaar',
    'Jugaad',
    'Dabba',
    'Chai',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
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
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        children: [
                          Text(
                            'Add custom words for better captioning accuracy.',
                            style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                          ),
                          SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: wordController,
                                  decoration: InputDecoration(
                                    hintText: 'Enter word',
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(width: 8),
                              ElevatedButton(
                                onPressed: () {
                                  // TODO: Add word logic
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.grey[900],
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: Text('Add'),
                              ),
                            ],
                          ),
                          SizedBox(height: 16),
                          Divider(),
                          ListView.builder(
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
                            itemCount: words.length,
                            itemBuilder: (context, index) {
                              return ListTile(
                                leading: Icon(Icons.bookmark),
                                title: Text(words[index]),
                                trailing: Icon(Icons.delete_outline),
                                onTap: () {
                                  // TODO: Remove word logic
                                },
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
