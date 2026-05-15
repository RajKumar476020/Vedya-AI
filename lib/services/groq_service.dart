import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class NetworkException implements Exception {
  final String message;
  final String? originalError;
  final bool isConnectivityIssue;
  final bool isDnsIssue;
  final bool isTimeoutIssue;

  NetworkException({
    required this.message,
    this.originalError,
    this.isConnectivityIssue = false,
    this.isDnsIssue = false,
    this.isTimeoutIssue = false,
  });

  @override
  String toString() => message;
}

class GroqService {
  final String _apiKey = 'YOUR_API_KEY';
  final String _apiUrl = 'https://api.groq.com/openai/v1/chat/completions';
  final Duration _requestTimeout = const Duration(seconds: 30);
  final int _maxRetries = 2;

  NetworkException _classifyNetworkError(dynamic error, String context) {
    final errorStr = error.toString().toLowerCase();

    if (error is SocketException) {
      if (errorStr.contains('host') || errorStr.contains('lookup') || errorStr.contains('dns')) {
        return NetworkException(
          message: 'Internet connection unavailable. Please check your network.',
          originalError: error.toString(),
          isDnsIssue: true,
          isConnectivityIssue: true,
        );
      }
      return NetworkException(
        message: 'Unable to connect to Vedya AI right now. Please check your internet.',
        originalError: error.toString(),
        isConnectivityIssue: true,
      );
    }

    if (error is TimeoutException) {
      return NetworkException(
        message: 'Request took too long. Please check your internet speed and try again.',
        originalError: error.toString(),
        isTimeoutIssue: true,
      );
    }

    if (error is HttpException) {
      return NetworkException(
        message: 'Unable to connect to Vedya AI right now.',
        originalError: error.toString(),
        isConnectivityIssue: true,
      );
    }

    return NetworkException(
      message: 'Unable to connect to Vedya AI right now. Please try again.',
      originalError: error.toString(),
    );
  }

  Future<http.Response> _makeRequestWithRetry(
    Future<http.Response> Function() request,
    String context,
  ) async {
    int attempts = 0;
    late http.Response response;

    while (attempts < _maxRetries + 1) {
      try {
        attempts++;
        response = await request().timeout(_requestTimeout);
        return response;
      } on TimeoutException catch (e) {
        if (attempts <= _maxRetries) {
          await Future.delayed(Duration(milliseconds: 500 * attempts));
          continue;
        }
        throw _classifyNetworkError(e, context);
      } on SocketException catch (e) {
        throw _classifyNetworkError(e, context);
      } on HttpException catch (e) {
        throw _classifyNetworkError(e, context);
      } catch (e) {
        if (attempts <= _maxRetries && (e is SocketException || e is TimeoutException || e.toString().contains('Connection'))) {
          await Future.delayed(Duration(milliseconds: 500 * attempts));
          continue;
        }
        throw _classifyNetworkError(e, context);
      }
    }

    return response;
  }

  Future<Map<String, dynamic>> analyzeProblem(String problem, String language) async {
    final String systemPrompt = """
You are Vedya, an expert Ayurveda wellness consultant. 
Provide a deep, empathetic, and human-like wellness analysis based on Ayurvedic principles.

CRITICAL LANGUAGE RULES:
|- If the user writes in Hindi or requests Hindi, you MUST use Devanagari script (हिंदी वर्णमाला). NEVER use English alphabets for Hindi words (No Hinglish).
|- If the user writes in English, use English.

Always respond in this exact JSON structure:
{
  "problem_summary": "A detailed but concise summary of the issue from an Ayurvedic perspective.",
  "root_cause": "Explaining the imbalance (Dosha/Dhatu) that caused this in natural language.",
  "remedies": ["Direct actions to take, e.g., food habits, routines."],
  "aushadhiya": ["Specific Ayurvedic herbs or home remedies. Include simple preparation/usage: e.g., 'Take 1 tsp Triphala Churna with warm water at night', 'Boil 1 inch Ginger in water for 5 mins'. Mention common Indian names."],
  "lifestyle_tips": ["Practical Ayurvedic lifestyle changes (Dinacharya/Ritucharya). Be specific: e.g., 'Wake up during Brahma Muhurta (around 5:30 AM)', 'Perform Surya Namaskar', 'Avoid sleeping immediately after meals'."],
  "safety_note": "A gentle warning or emergency advice."
}

Style Guidelines:
|- Avoid robotic or list-heavy tones. Use sentences that feel natural and warm.
|- Focus on healing, not just fixing symptoms.
|- If symptoms are severe (emergency), the 'safety_note' must be: 'कृपया तुरंत चिकित्सा सहायता लें।' or 'Please seek immediate medical attention.'
""";

    try {
      final response = await _makeRequestWithRetry(
        () => http.post(
          Uri.parse(_apiUrl),
          headers: {
            'Authorization': 'Bearer $_apiKey',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'model': 'llama-3.3-70b-versatile',
            'messages': [
              {'role': 'system', 'content': systemPrompt},
              {'role': 'user', 'content': "Language: $language. Problem: $problem"},
            ],
            'response_format': {'type': 'json_object'},
            'temperature': 0.6,
          }),
        ),
        'analyzeProblem',
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        return jsonDecode(decoded['choices'][0]['message']['content']);
      } else {
        throw NetworkException(
          message: 'Unable to connect to Vedya AI right now.',
          originalError: 'HTTP ${response.statusCode}',
        );
      }
    } on NetworkException {
      rethrow;
    } catch (e) {
      print('Error in analyzeProblem: $e');
      throw _classifyNetworkError(e, 'analyzeProblem');
    }
  }

  Future<Map<String, dynamic>> generateAssessmentResult(List<Map<String, dynamic>> answers, String language) async {
    final String systemPrompt = """
You are Vedya, an expert Ayurveda wellness consultant. 
Determine the body type (Prakriti) and current imbalances based on the assessment.

CRITICAL LANGUAGE RULES:
|- If language is 'hi', use Devanagari script ONLY. No Romanized Hindi.

Always respond in this exact JSON structure:
{
  "body_type": "...",
  "dominant_dosha": "...",
  "description": "A warm, human-like description of this body type.",
  "imbalances": ["Possible issues they might face."],
  "dietary_guidance": {
    "suit": ["Foods to eat"],
    "avoid": ["Foods to reduce"]
  },
  "aushadhiya": ["Specific herbs or natural tonics suited for this body type (Prakriti). Include brief preparation instruction."],
  "wellness_habits": ["Detailed Ayurvedic lifestyle and mental wellness tips (Dinacharya/Aahar-Vihar)."],
  "safety_note": "..."
}
""";

    try {
      final response = await _makeRequestWithRetry(
        () => http.post(
          Uri.parse(_apiUrl),
          headers: {
            'Authorization': 'Bearer $_apiKey',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'model': 'llama-3.3-70b-versatile',
            'messages': [
              {'role': 'system', 'content': systemPrompt},
              {'role': 'user', 'content': "Language: $language. Answers: ${jsonEncode(answers)}"},
            ],
            'response_format': {'type': 'json_object'},
            'temperature': 0.6,
          }),
        ),
        'generateAssessmentResult',
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(utf8.decode(response.bodyBytes));
        return jsonDecode(decoded['choices'][0]['message']['content']);
      } else {
        throw NetworkException(
          message: 'Unable to connect to Vedya AI right now.',
          originalError: 'HTTP ${response.statusCode}',
        );
      }
    } on NetworkException {
      rethrow;
    } catch (e) {
      print('Error in generateAssessmentResult: $e');
      throw _classifyNetworkError(e, 'generateAssessmentResult');
    }
  }
}
