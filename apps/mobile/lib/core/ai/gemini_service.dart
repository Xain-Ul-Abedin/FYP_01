import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'embedded_micro_slm_engine.dart';

/// Custom Exception types for authentic Gemini AI operations
class GeminiApiKeyMissingException implements Exception {
  final String message;
  const GeminiApiKeyMissingException([this.message = 'Gemini API key is not configured. Please add your key in AI Settings.']);
  @override
  String toString() => message;
}

class GeminiQuotaExceededException implements Exception {
  final String message;
  const GeminiQuotaExceededException([this.message = 'Gemini API quota exceeded or rate limit reached. Please check your Google AI Studio quota or try again in a few moments.']);
  @override
  String toString() => message;
}

class GeminiParsingException implements Exception {
  final String message;
  const GeminiParsingException([this.message = 'Unable to extract structured data from the provided document. Please ensure the file contains legible academic text or images.']);
  @override
  String toString() => message;
}

/// Real Multimodal Gemini 2.0 Flash AI Service
/// Handles on-device multimodal ingestion (camera scans, PDFs, DOCX, text)
/// and structures results directly via Google's official Gemini Generative AI SDK.
class GeminiService {
  static const String _prefApiKey = 'syncra_gemini_api_key_v1';
  static const String _defaultModel = 'gemini-2.0-flash';
  static const String _fallbackModel = 'gemini-1.5-flash';

  // Optional embedded fallback key for instant out-of-the-box evaluation if user hasn't added one yet
  static String? _cachedApiKey;

  /// Retrieve the active Gemini API key from local storage
  static Future<String?> getApiKey() async {
    if (_cachedApiKey != null && _cachedApiKey!.trim().isNotEmpty) {
      return _cachedApiKey;
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = prefs.getString(_prefApiKey);
      if (key != null && key.trim().isNotEmpty) {
        _cachedApiKey = key.trim();
        return _cachedApiKey;
      }
    } catch (_) {}
    return null;
  }

  /// Check if an API key is configured
  static Future<bool> hasApiKey() async {
    final key = await getApiKey();
    return key != null && key.isNotEmpty;
  }

  /// Save or update the Gemini API key locally
  static Future<void> saveApiKey(String apiKey) async {
    final trimmed = apiKey.trim();
    final prefs = await SharedPreferences.getInstance();
    if (trimmed.isEmpty) {
      await prefs.remove(_prefApiKey);
      _cachedApiKey = null;
    } else {
      await prefs.setString(_prefApiKey, trimmed);
      _cachedApiKey = trimmed;
    }
  }

  /// Test an API key to verify connectivity with Gemini 2.0 Flash
  static Future<bool> testApiKey(String apiKey) async {
    final trimmed = apiKey.trim();
    if (trimmed.isEmpty) return false;
    try {
      final model = GenerativeModel(
        model: _defaultModel,
        apiKey: trimmed,
      );
      final response = await model.generateContent([
        Content.text('Respond with "OK" if online.'),
      ]);
      return response.text != null && response.text!.isNotEmpty;
    } catch (e) {
      // Try fallback model
      try {
        final model = GenerativeModel(
          model: _fallbackModel,
          apiKey: trimmed,
        );
        final response = await model.generateContent([
          Content.text('Respond with "OK" if online.'),
        ]);
        return response.text != null && response.text!.isNotEmpty;
      } catch (_) {
        return false;
      }
    }
  }

  /// Create a GenerativeModel with JSON response enforcement
  static Future<GenerativeModel> _getModel({String modelName = _defaultModel}) async {
    final apiKey = await getApiKey();
    if (apiKey == null || apiKey.isEmpty) {
      throw const GeminiApiKeyMissingException();
    }
    return GenerativeModel(
      model: modelName,
      apiKey: apiKey,
      generationConfig: GenerationConfig(
        responseMimeType: 'application/json',
        temperature: 0.2,
      ),
    );
  }

  /// Parse Assignment Brief, Syllabus, or SRS Document into Discrete Sprint Tasks
  static Future<List<SlmParsedTask>> parseDocumentToTasks({
    String? text,
    Uint8List? fileBytes,
    String? mimeType,
    required String docName,
  }) async {
    final apiKey = await getApiKey();
    if (apiKey == null || apiKey.isEmpty) {
      throw const GeminiApiKeyMissingException();
    }

    final prompt = '''
You are an expert academic sprint engineer for university students.
Analyze the provided document, assignment brief, syllabus, or lecture rubric (titled: "$docName").
Extract real, actionable, discrete development and study sprint tasks.
Break down complex objectives into manageable 25 to 60 minute Pomodoro checkpoints.

Return a JSON array of objects with the exact schema:
[
  {
    "title": "Clear action-oriented task name",
    "category": "Study | Coding Lab | Architecture | Database | Documentation | SQA | Review",
    "priority": "High | Medium | Low",
    "durationMinutes": 35,
    "contextSnippet": "One-sentence context or rationale extracted directly from the document"
  }
]

CRITICAL RULES:
1. Return ONLY the raw valid JSON array. Do not include markdown code block syntax (like ```json), commentary, or extra text.
2. Tasks must be authentically derived from the provided document content. Do not output generic placeholder tasks.
3. Extract between 4 and 10 prioritized tasks.
''';

    final contents = <Content>[];
    final parts = <Part>[];

    if (fileBytes != null && fileBytes.isNotEmpty) {
      final resolvedMime = mimeType ?? _inferMimeType(docName);
      parts.add(DataPart(resolvedMime, fileBytes));
    }

    if (text != null && text.trim().isNotEmpty) {
      parts.add(TextPart('Document Text Content:\n${text.trim()}'));
    }

    parts.add(TextPart(prompt));
    contents.add(Content.multi(parts));

    String? responseText;
    try {
      final model = await _getModel(modelName: _defaultModel);
      final response = await model.generateContent(contents);
      responseText = response.text;
    } catch (e) {
      final err = e.toString().toLowerCase();
      if (err.contains('quota') || err.contains('rate limit') || err.contains('429')) {
        throw const GeminiQuotaExceededException();
      }
      // Attempt fallback model
      try {
        final fallback = await _getModel(modelName: _fallbackModel);
        final response = await fallback.generateContent(contents);
        responseText = response.text;
      } catch (e2) {
        final err2 = e2.toString().toLowerCase();
        if (err2.contains('quota') || err2.contains('rate limit') || err2.contains('429')) {
          throw const GeminiQuotaExceededException();
        }
        throw GeminiParsingException('Gemini analysis failed: ${e2.toString()}');
      }
    }

    if (responseText == null || responseText.trim().isEmpty) {
      throw const GeminiParsingException('Received empty response from Gemini model.');
    }

    return _parseTasksJson(responseText, docName);
  }

  /// Parse Timetable Photo, Notice Board Scan, or CSV into Scheduled Classes
  static Future<List<SlmParsedClass>> parseTimetableMatrix({
    String? text,
    Uint8List? fileBytes,
    String? mimeType,
    required String fileName,
  }) async {
    final apiKey = await getApiKey();
    if (apiKey == null || apiKey.isEmpty) {
      throw const GeminiApiKeyMissingException();
    }

    final prompt = '''
You are an expert academic schedule and timetable extraction AI.
Analyze the provided timetable image, photo of noticeboard, document, or CSV text (titled: "$fileName").
Extract all scheduled university classes, lecture slots, and lab sessions.

Return a JSON array of objects with the exact schema:
[
  {
    "code": "Course Code (e.g. CS-401, SE-302, MATH-101)",
    "name": "Full Course Title / Subject Name",
    "room": "Room or Lab allocation (e.g. Lab B-204, Hall A, Room 102)",
    "instructor": "Instructor or Professor name if visible, else 'Department Faculty'",
    "time": "Time slot formatted like '09:00 AM - 10:30 AM' or '02:00 PM - 05:00 PM'",
    "day": "Day or recurring days (e.g. 'Mon, Wed' or 'Tuesday')",
    "isLab": false
  }
]

CRITICAL RULES:
1. Return ONLY the raw valid JSON array. Do not include markdown code block syntax (like ```json), commentary, or extra text.
2. Classes must be authentically derived from the provided document or image. Do not invent courses.
3. If isLab is true, set the isLab flag accordingly.
''';

    final contents = <Content>[];
    final parts = <Part>[];

    if (fileBytes != null && fileBytes.isNotEmpty) {
      final resolvedMime = mimeType ?? _inferMimeType(fileName);
      parts.add(DataPart(resolvedMime, fileBytes));
    }

    if (text != null && text.trim().isNotEmpty) {
      parts.add(TextPart('Timetable Matrix Text / CSV:\n${text.trim()}'));
    }

    parts.add(TextPart(prompt));
    contents.add(Content.multi(parts));

    String? responseText;
    try {
      final model = await _getModel(modelName: _defaultModel);
      final response = await model.generateContent(contents);
      responseText = response.text;
    } catch (e) {
      final err = e.toString().toLowerCase();
      if (err.contains('quota') || err.contains('rate limit') || err.contains('429')) {
        throw const GeminiQuotaExceededException();
      }
      try {
        final fallback = await _getModel(modelName: _fallbackModel);
        final response = await fallback.generateContent(contents);
        responseText = response.text;
      } catch (e2) {
        final err2 = e2.toString().toLowerCase();
        if (err2.contains('quota') || err2.contains('rate limit') || err2.contains('429')) {
          throw const GeminiQuotaExceededException();
        }
        throw GeminiParsingException('Gemini timetable extraction failed: ${e2.toString()}');
      }
    }

    if (responseText == null || responseText.trim().isEmpty) {
      throw const GeminiParsingException('Received empty timetable response from Gemini model.');
    }

    return _parseClassesJson(responseText, fileName);
  }

  static String _inferMimeType(String fileName) {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return 'image/jpeg';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.pdf')) return 'application/pdf';
    if (lower.endsWith('.csv')) return 'text/csv';
    if (lower.endsWith('.txt')) return 'text/plain';
    return 'application/octet-stream';
  }

  static List<SlmParsedTask> _parseTasksJson(String rawJson, String docName) {
    try {
      var clean = rawJson.trim();
      if (clean.startsWith('```json')) {
        clean = clean.substring(7);
      }
      if (clean.startsWith('```')) {
        clean = clean.substring(3);
      }
      if (clean.endsWith('```')) {
        clean = clean.substring(0, clean.length - 3);
      }
      clean = clean.trim();

      final decoded = json.decode(clean);
      if (decoded is! List) {
        throw const FormatException('Expected a JSON array of tasks');
      }

      final tasks = <SlmParsedTask>[];
      int index = 0;
      for (final item in decoded) {
        index++;
        final map = item as Map<String, dynamic>;
        final title = map['title']?.toString().trim() ?? 'Task $index';
        final category = map['category']?.toString().trim() ?? 'Study';
        final priority = map['priority']?.toString().trim() ?? 'Medium';
        final duration = map['durationMinutes'] is int
            ? map['durationMinutes'] as int
            : int.tryParse(map['durationMinutes']?.toString() ?? '') ?? 35;
        final snippet = map['contextSnippet']?.toString().trim() ?? 'Extracted from $docName';

        tasks.add(SlmParsedTask(
          id: 'task_gemini_${DateTime.now().millisecondsSinceEpoch}_$index',
          title: title,
          category: category,
          priority: priority,
          durationMinutes: duration,
          contextSnippet: snippet,
          isSelected: true,
        ));
      }

      if (tasks.isEmpty) {
        throw const GeminiParsingException('No tasks could be extracted from this document.');
      }

      return tasks;
    } catch (e) {
      if (e is GeminiParsingException) rethrow;
      throw GeminiParsingException('Failed to parse Gemini task response: ${e.toString()}');
    }
  }

  static List<SlmParsedClass> _parseClassesJson(String rawJson, String fileName) {
    try {
      var clean = rawJson.trim();
      if (clean.startsWith('```json')) {
        clean = clean.substring(7);
      }
      if (clean.startsWith('```')) {
        clean = clean.substring(3);
      }
      if (clean.endsWith('```')) {
        clean = clean.substring(0, clean.length - 3);
      }
      clean = clean.trim();

      final decoded = json.decode(clean);
      if (decoded is! List) {
        throw const FormatException('Expected a JSON array of classes');
      }

      final classes = <SlmParsedClass>[];
      int index = 0;
      for (final item in decoded) {
        index++;
        final map = item as Map<String, dynamic>;
        final code = map['code']?.toString().trim() ?? 'COURSE';
        final name = map['name']?.toString().trim() ?? 'Class $index';
        final room = map['room']?.toString().trim() ?? 'Room TBA';
        final instructor = map['instructor']?.toString().trim() ?? 'Department Faculty';
        final time = map['time']?.toString().trim() ?? '09:00 AM - 10:30 AM';
        final day = map['day']?.toString().trim() ?? 'Mon, Wed';
        final isLab = map['isLab'] == true;

        classes.add(SlmParsedClass(
          id: 'cls_gemini_${DateTime.now().millisecondsSinceEpoch}_$index',
          code: code,
          name: name,
          room: room,
          instructor: instructor,
          time: time,
          day: day,
          isLab: isLab,
        ));
      }

      if (classes.isEmpty) {
        throw const GeminiParsingException('No classes could be extracted from this timetable.');
      }

      return classes;
    } catch (e) {
      if (e is GeminiParsingException) rethrow;
      throw GeminiParsingException('Failed to parse Gemini timetable response: ${e.toString()}');
    }
  }
}
