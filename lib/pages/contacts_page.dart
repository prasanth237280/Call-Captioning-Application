import 'package:flutter/material.dart';

import '../widgets/nagish_header.dart';

import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:url_launcher/url_launcher.dart';


class ContactsPage extends StatefulWidget {
  @override
  _ContactsPageState createState() => _ContactsPageState();
}

class _ContactsPageState extends State<ContactsPage> {
  List<Contact> contacts = [];

  @override
  void initState() {
    super.initState();
    fetchDeviceContacts();
  }

  Future<void> fetchDeviceContacts() async {
    if (await FlutterContacts.requestPermission()) {
      List<Contact> deviceContacts = await FlutterContacts.getContacts(withProperties: true);
      setState(() {
        contacts = deviceContacts.where((c) => c.phones.isNotEmpty).toList();
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Contacts permission denied')),
      );
    }
  }

  void callContact(String phoneNumber) async {
    final Uri callUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(callUri)) {
      await launchUrl(callUri);
      // TODO: Navigate to call captioning page after call is initiated
      // Navigator.push(context, MaterialPageRoute(builder: (context) => CallCaptioningPage(phoneNumber: phoneNumber)));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not launch dialer')),
      );
    }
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
                          'Select a contact to start a call.',
                          style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                        ),
                        SizedBox(height: 16),
                        Container(
                          height: mediaQuery.size.height * 0.5,
                          child: ListView.builder(
                            shrinkWrap: true,
                            itemCount: contacts.length,
                            itemBuilder: (context, index) {
                              final contact = contacts[index];
                              final phone = contact.phones.isNotEmpty ? contact.phones.first.number : '';
                              return ListTile(
                                leading: CircleAvatar(
                                  child: Icon(Icons.person),
                                ),
                                title: Text(contact.displayName ?? ''),
                                subtitle: Text(phone),
                                trailing: IconButton(
                                  icon: Icon(Icons.call, color: Colors.green),
                                  onPressed: () {
                                    if (phone.isNotEmpty) {
                                      callContact(phone);
                                    } else {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text('No phone number available')),
                                      );
                                    }
                                  },
                                ),
                                onTap: () {
                                  // Optionally, navigate to chat or other features
                                },
                              );
                            },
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
