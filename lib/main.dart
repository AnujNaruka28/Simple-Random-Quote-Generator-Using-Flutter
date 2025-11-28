import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  await dotenv.load(fileName: '.env');
  runApp(const RandomQuoteApp());
}

class RandomQuoteApp extends StatelessWidget {
  const RandomQuoteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wisdom Quotes',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const RandomQuoteScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class RandomQuoteScreen extends StatefulWidget {
  const RandomQuoteScreen({super.key});

  @override
  State<RandomQuoteScreen> createState() => _RandomQuoteScreenState();
}

class _RandomQuoteScreenState extends State<RandomQuoteScreen> {
  String _quote = 'Tap the button to get a random quote';
  bool _isLoading = false;

  final List<String> _fallbackQuotes = [
    'The only way to do great work is to love what you do. - Steve Jobs',
    'Innovation distinguishes between a leader and a follower. - Steve Jobs',
    'Stay hungry, stay foolish. - Steve Jobs',
    'Think different. - Apple',
    'The future belongs to those who believe in the beauty of their dreams. - Eleanor Roosevelt'
  ];

  Future<void> _getRandomQuote() async {
  setState(() {
    _isLoading = true;
    _quote = 'Loading quote...';
  });

  try {
    final response = await http.get(
      Uri.parse('https://api.api-ninjas.com/v2/randomquotes?categories=success,wisdom'),
      headers: {
        'X-Api-Key': dotenv.env['API_KEY'] ?? '',
        'Accept': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      if (data.isNotEmpty) {
        setState(() {
          _quote = '${data[0]['quote']}\n- ${data[0]['author']}';
        });
      } else {
        _showFallbackQuote();
      }
    } else {
      _showFallbackQuote();
      print('API Error: ${response.statusCode} - ${response.body}');
    }
  } catch (e) {
    print('Error: $e');
    _showFallbackQuote();
  } finally {
    setState(() {
      _isLoading = false;
    });
  }
}

  void _showFallbackQuote() {
    setState(() {
      _quote = _fallbackQuotes[DateTime.now().second % _fallbackQuotes.length];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Wisdom Quotes'),
        centerTitle: true,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    _quote,
                    style: const TextStyle(fontSize: 18),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _isLoading ? null : _getRandomQuote,
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text('Get Random Quote'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}