import 'package:flutter/material.dart';
import 'package:lost_links/views/admin/admin.dashboard.view.dart';
import 'package:lost_links/views/admin/admin.report.view.dart';
import 'package:lost_links/views/admin/admin.user.view.dart';

class AdminMainNavigationView extends StatefulWidget {
  final String token;

  const AdminMainNavigationView({super.key, required this.token});

  @override
  State<AdminMainNavigationView> createState() =>
      _AdminMainNavigationViewState();
}

class _AdminMainNavigationViewState extends State<AdminMainNavigationView> {
  int _currentIndex = 0;

  late final List<Widget> _adminPages;

  @override
  void initState() {
    super.initState();
    _adminPages = [
      AdminDashboardView(token: widget.token,),
      AdminReport(token: widget.token),
      AdminUser(token: widget.token), 
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _adminPages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.description_outlined),
            label: 'Reports',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people_outline),
            label: 'Users',
          ),
        ],
      ),
    );
  }
}
