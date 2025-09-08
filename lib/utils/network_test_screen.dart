import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../config/api_config.dart';

class NetworkTestScreen extends StatefulWidget {
  const NetworkTestScreen({super.key});

  @override
  State<NetworkTestScreen> createState() => _NetworkTestScreenState();
}

class _NetworkTestScreenState extends State<NetworkTestScreen> {
  String _testResult = 'Tap button to test connection';
  bool _isLoading = false;

  Future<void> _testConnection() async {
    setState(() {
      _isLoading = true;
      _testResult = 'Testing connection to dev tunnel...';
    });

    try {
      // Test basic connectivity to health endpoint
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/health'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _testResult = '✅ Connection successful!\n'
              'Status: ${response.statusCode}\n'
              'URL: ${ApiConfig.baseUrl}/health\n'
              'Response: ${data.toString()}\n\n'
              'Dev tunnel is working correctly!';
        });
      } else {
        setState(() {
          _testResult = '⚠️ Connection failed!\n'
              'Status: ${response.statusCode}\n'
              'URL: ${ApiConfig.baseUrl}/health\n'
              'Response: ${response.body}';
        });
      }
    } catch (e) {
      setState(() {
        _testResult = '❌ Connection error:\n$e\n\n'
            'Make sure:\n'
            '1. Dev tunnel is running\n'
            '2. Backend server is running\n'
            '3. URL is correct: ${ApiConfig.baseUrl}';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Network Test'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'API Configuration:',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('Base URL: ${ApiConfig.baseUrl}'),
                    Text('Timeout: ${ApiConfig.timeout.inSeconds}s'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isLoading ? null : _testConnection,
              child: _isLoading
                  ? const CircularProgressIndicator()
                  : const Text('Test Connection'),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: SingleChildScrollView(
                    child: Text(
                      _testResult,
                      style: const TextStyle(fontFamily: 'monospace'),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}