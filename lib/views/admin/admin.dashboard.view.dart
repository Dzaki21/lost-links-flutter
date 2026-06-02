import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:fl_chart/fl_chart.dart';
import 'package:path_provider/path_provider.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:convert';
import 'dart:io';
import 'package:excel/excel.dart' hide Border;

class AdminDashboardView extends StatefulWidget {
  final String? token;

  const AdminDashboardView({super.key, this.token});

  @override
  State<AdminDashboardView> createState() => _AdminDashboardViewState();
}

class _AdminDashboardViewState extends State<AdminDashboardView> {
  Map<String, dynamic> _apiOverviewData = {
    'total': '0', 'lost': '0', 'found': '0', 'users': '0',
  };
  List<dynamic> _apiUsersData = [];
  bool _isLoading = true;
  bool _isExporting = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _fetchDashboardData();
  }

  Future<void> _fetchDashboardData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final dashResponse = await http.get(
        Uri.parse("http://localhost:3000/api/admin/dashboard"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer ${widget.token ?? ''}",
        },
      );

      final usersResponse = await http.get(
        Uri.parse("http://localhost:3000/api/admin/users"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer ${widget.token ?? ''}",
        },
      );

      if (dashResponse.statusCode == 200) {
        final Map<String, dynamic> responseBody = jsonDecode(dashResponse.body);
        final Map<String, dynamic> data = responseBody['data'] ?? {};

        setState(() {
          _apiOverviewData = {
            'total': (data['total_reports'] ?? 0).toString(),
            'lost': (data['total_lost'] ?? 0).toString(),
            'found': (data['total_found'] ?? 0).toString(),
            'users': (data['total_users'] ?? 0).toString(),
          };
        });
      }

      if (usersResponse.statusCode == 200) {
        final usersBody = jsonDecode(usersResponse.body);
        setState(() {
          _apiUsersData = usersBody['data'] ?? usersBody ?? [];
        });
      }

      setState(() => _isLoading = false);
    } catch (e) {
      setState(() {
        _errorMessage = 'Tidak dapat terhubung: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _exportToExcel() async {
    setState(() => _isExporting = true);

    try {
      // Cek permission hanya untuk Android < 10
      if (Platform.isAndroid) {
        final androidInfo = await DeviceInfoPlugin().androidInfo;
        if (androidInfo.version.sdkInt < 29) {
          final status = await Permission.storage.request();
          if (!status.isGranted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Permission storage diperlukan untuk export'),
                backgroundColor: Colors.red,
              ),
            );
            setState(() => _isExporting = false);
            return;
          }
        }
      }

      final excel = Excel.createExcel();

      // Sheet 1: Overview
      final overviewSheet = excel['Overview'];
      overviewSheet.appendRow([
        TextCellValue('Kategori'),
        TextCellValue('Jumlah'),
      ]);
      overviewSheet.appendRow([TextCellValue('Total Reports'), TextCellValue(_apiOverviewData['total'] ?? '0')]);
      overviewSheet.appendRow([TextCellValue('Lost'), TextCellValue(_apiOverviewData['lost'] ?? '0')]);
      overviewSheet.appendRow([TextCellValue('Found'), TextCellValue(_apiOverviewData['found'] ?? '0')]);
      overviewSheet.appendRow([TextCellValue('Users'), TextCellValue(_apiOverviewData['users'] ?? '0')]);

      // Sheet 2: Users
      final usersSheet = excel['Users'];
      usersSheet.appendRow([
        TextCellValue('ID'),
        TextCellValue('Name'),
        TextCellValue('Email'),
        TextCellValue('Role'),
        TextCellValue('Joined'),
      ]);

      for (final user in _apiUsersData) {
        final createdAt = (user['createdAt'] ?? '').toString().length >= 10
            ? user['createdAt'].toString().substring(0, 10)
            : '';
        usersSheet.appendRow([
          TextCellValue(user['id']?.toString() ?? ''),
          TextCellValue(user['name'] ?? ''),
          TextCellValue(user['email'] ?? ''),
          TextCellValue(user['role'] ?? ''),
          TextCellValue(createdAt),
        ]);
      }

      excel.delete('Sheet1');

      // Simpan ke app documents directory (tidak perlu permission di Android 10+)
      final directory = await getApplicationDocumentsDirectory();
      final filePath = '${directory.path}/dashboard_export.xlsx';
      final fileBytes = excel.encode();

      if (fileBytes != null) {
        final file = File(filePath);
        await file.writeAsBytes(fileBytes);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('File disimpan di: $filePath'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal export: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Admin Panel', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: _isExporting
                ? const Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : ElevatedButton.icon(
                    onPressed: _exportToExcel,
                    icon: const Icon(Icons.download, size: 18),
                    label: const Text('Export'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _fetchDashboardData,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _errorMessage.isNotEmpty
                ? Center(child: Text(_errorMessage, style: const TextStyle(color: Colors.red)))
                : SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Dashboard Overview',
                            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 24),
                        _buildGridOverview(),
                        const SizedBox(height: 20),
                        _buildPieChart(),
                        const SizedBox(height: 28),
                        const Text('All Users',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        _apiUsersData.isEmpty
                            ? const Center(child: Text('Belum ada user.'))
                            : _buildListUsers(),
                      ],
                    ),
                  ),
      ),
    );
  }

  Widget _buildGridOverview() => GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 1.25,
        children: [
          _buildCardOverview(_apiOverviewData['total'], 'TOTAL', Icons.description_outlined, Colors.blue),
          _buildCardOverview(_apiOverviewData['lost'], 'LOST', Icons.error_outline, Colors.red),
          _buildCardOverview(_apiOverviewData['found'], 'FOUND', Icons.check_circle_outline, Colors.green),
          _buildCardOverview(_apiOverviewData['users'], 'USERS', Icons.people_outline, Colors.orange),
        ],
      );

  Widget _buildCardOverview(String? count, String label, IconData icon, Color color) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const Spacer(),
            Text(count ?? '0', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
          ],
        ),
      );

  Widget _buildPieChart() {
    final lost = double.tryParse(_apiOverviewData['lost'] ?? '0') ?? 0;
    final found = double.tryParse(_apiOverviewData['found'] ?? '0') ?? 0;
    final users = double.tryParse(_apiOverviewData['users'] ?? '0') ?? 0;
    final total = lost + found + users;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Statistik',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          total == 0
              ? const Center(child: Text('Belum ada data.'))
              : SizedBox(
                  height: 200,
                  child: PieChart(
                    PieChartData(
                      sectionsSpace: 3,
                      centerSpaceRadius: 40,
                      sections: [
                        PieChartSectionData(
                          value: lost,
                          title: 'Lost\n${lost.toInt()}',
                          color: Colors.red,
                          radius: 60,
                          titleStyle: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                        PieChartSectionData(
                          value: found,
                          title: 'Found\n${found.toInt()}',
                          color: Colors.green,
                          radius: 60,
                          titleStyle: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                        PieChartSectionData(
                          value: users,
                          title: 'Users\n${users.toInt()}',
                          color: Colors.orange,
                          radius: 60,
                          titleStyle: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLegend(Colors.red, 'Lost'),
              const SizedBox(width: 16),
              _buildLegend(Colors.green, 'Found'),
              const SizedBox(width: 16),
              _buildLegend(Colors.orange, 'Users'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegend(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 13)),
      ],
    );
  }

  Widget _buildListUsers() => ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _apiUsersData.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, index) {
          final user = _apiUsersData[index];
          final String createdAt = (user['createdAt'] ?? '').toString().length >= 10
              ? (user['createdAt'] ?? '').toString().substring(0, 10)
              : '';

          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.blue.shade50,
                child: Text(
                  (user['name'] ?? 'U')[0].toUpperCase(),
                  style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
                ),
              ),
              title: Text(user['name'] ?? 'No Name',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(user['email'] ?? ''),
                  Text('Joined: $createdAt',
                      style: const TextStyle(fontSize: 11, color: Colors.grey)),
                ],
              ),
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: user['role'] == 'admin'
                      ? Colors.blue.shade50
                      : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  (user['role'] ?? 'user').toUpperCase(),
                  style: TextStyle(
                    fontSize: 11,
                    color: user['role'] == 'admin' ? Colors.blue : Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          );
        },
      );
}