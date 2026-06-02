import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/report.model.dart';

class ReportService {
  static const String baseUrl = 'http://localhost:3000/api';

  static Future<List<ReportModel>> getReports() async {
    final response = await http.get(Uri.parse('$baseUrl/reports'));

    debugPrint('STATUS: ${response.statusCode}');
    debugPrint('BODY: ${response.body}');

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List list = data['data'];
      return list.map((e) => ReportModel.fromJson(e)).toList();
    } else {
      throw Exception('Gagal mengambil data laporan');
    }
  }
}