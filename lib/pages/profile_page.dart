import 'package:flutter/material.dart';
import 'settings_page.dart';
import '../widgets/nagish_header.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

// ...existing code...
    class ProfilePage extends StatefulWidget {
      @override
      _ProfilePageState createState() => _ProfilePageState();
    }

    class _ProfilePageState extends State<ProfilePage> {
  Future<Map<String, dynamic>?> getProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');
    if (token == null) return null;
  final url = Uri.parse('http://172.16.4.252:8000/profile');
    final response = await http.get(
      url,
      headers: {
        'Authorization': 'Bearer $token',
      },
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    return null;
  }
      Map<String, dynamic>? profileData;
      bool isLoading = true;

      @override
      void initState() {
        super.initState();
        fetchProfile();
      }

      Future<void> fetchProfile() async {
        final data = await getProfile();
        setState(() {
          profileData = data;
          isLoading = false;
        });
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
                    isLoading
                        ? Padding(
                            padding: const EdgeInsets.all(32.0),
                            child: CircularProgressIndicator(),
                          )
                        : profileData == null
                            ? Padding(
                                padding: const EdgeInsets.all(32.0),
                                child: Text('Failed to load profile.'),
                              )
                            : Card(
                                elevation: 4,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(24.0),
                                  child: Column(
                                    children: [
                                      CircleAvatar(
                                        radius: 40,
                                        backgroundImage: AssetImage('assets/logo.png'),
                                      ),
                                      SizedBox(height: 16),
                                      Text(
                                        profileData!["username"] ?? '',
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      SizedBox(height: 8),
                                      Text(
                                        profileData!["email"] ?? '',
                                        style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                                      ),
                                      SizedBox(height: 8),
                                      Text(
                                        profileData!["_id"] ?? '',
                                        style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                                      ),
                                      SizedBox(height: 16),
                                      Divider(),
                                      ListTile(
                                        leading: Icon(Icons.settings),
                                        title: Text('Settings'),
                                        trailing: Icon(Icons.arrow_forward_ios),
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(builder: (context) => SettingsPage()),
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
          ),
        );
      }
    }
