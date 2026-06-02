import 'package:flutter/material.dart';
import 'package:lost_links/models/report.model.dart';
import 'package:lost_links/services/report.service.dart';
import 'package:lost_links/views/home/detail.view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  List<ReportModel> reports = [];
  List<ReportModel> filteredReports = [];
  bool isLoading = true;
  String selectedFilter = 'All';
  String selectedSort = 'All';

  @override
  void initState() {
    super.initState();
    fetchReports();
  }

  Future<void> fetchReports() async {
    try {
      final data = await ReportService.getReports();
      debugPrint('DATA LENGTH: ${data.length}');
      setState(() {
        reports = data;
        filteredReports = data;
        isLoading = false;
        _applySort(); // langsung urutkan default
      });
    } catch (e) {
      debugPrint('ERROR FETCH: $e');
      setState(() => isLoading = false);
    }
  }

  void filterReports(String filter) {
    setState(() {
      selectedFilter = filter;
      if (filter == 'All') {
        filteredReports = reports;
      } else if (filter == 'Lost') {
        filteredReports = reports.where((r) => r.status == 'lost').toList();
      } else if (filter == 'Found') {
        filteredReports = reports.where((r) => r.status == 'found').toList();
      }
      _applySort();
    });
  }

  void _applySort() {
    if (selectedSort == 'All') {
      // urutan default: found, lalu lost, sisanya
      filteredReports.sort((a, b) {
        const order = {'found': 0, 'lost': 1};
        return (order[a.status] ?? 2).compareTo(order[b.status] ?? 2);
      });
    } else if (selectedSort == 'Found') {
      // found di atas
      filteredReports.sort((a, b) {
        if (a.status == 'found' && b.status != 'found') return -1;
        if (a.status != 'found' && b.status == 'found') return 1;
        return 0;
      });
    } else if (selectedSort == 'Lost') {
      // lost di atas
      filteredReports.sort((a, b) {
        if (a.status == 'lost' && b.status != 'lost') return -1;
        if (a.status != 'lost' && b.status == 'lost') return 1;
        return 0;
      });
    }
  }

  void _onSortSelected(String sort) {
    setState(() {
      selectedSort = sort;
      _applySort();
    });
  }

  String formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      final now = DateTime.now();
      final diff = now.difference(date).inDays;
      if (diff == 0) return 'Today';
      if (diff == 1) return 'Yesterday';
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Column(
            children: [
              // HEADER
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                decoration: BoxDecoration(
                  color: const Color(0xFF448AFF),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Text(
                          "LostLink",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: () {},
                          icon: const Icon(
                            Icons.notifications_none,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 42,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: const TextField(
                        decoration: InputDecoration(
                          hintText: "Search items...",
                          hintStyle: TextStyle(fontSize: 14),
                          prefixIcon: Icon(Icons.search),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // FILTER BUTTON
              Row(
                children: ['All', 'Lost', 'Found'].map((filter) {
                  final isSelected = selectedFilter == filter;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: GestureDetector(
                        onTap: () => filterReports(filter),
                        child: Container(
                          height: 40,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFF448AFF)
                                : Colors.white,
                            border: Border.all(color: const Color(0xFF448AFF)),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: Text(
                              filter == 'Lost'
                                  ? 'Lost Items'
                                  : filter == 'Found'
                                      ? 'Found Items'
                                      : filter,
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : Colors.black54,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),


              const SizedBox(height: 12),

              // LIST
              Expanded(
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : filteredReports.isEmpty
                        ? const Center(child: Text('Tidak ada laporan'))
                        : RefreshIndicator(
                            onRefresh: fetchReports,
                            child: ListView.builder(
                              itemCount: filteredReports.length,
                              itemBuilder: (context, index) {
                                final item = filteredReports[index];

                                return Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                        color: Colors.grey.shade300),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                    
                                      Container(
                                        height: 140,
                                        width: double.infinity,
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade300,
                                          borderRadius: const BorderRadius.only(
                                            topLeft: Radius.circular(14),
                                            topRight: Radius.circular(14),
                                          ),
                                        ),
                                        child: item.image != null
                                            ? ClipRRect(
                                                borderRadius:
                                                    const BorderRadius.only(
                                                  topLeft: Radius.circular(14),
                                                  topRight: Radius.circular(14),
                                                ),
                                                child: Image.network(
                                                  'http://localhost:3000/uploads/${item.image}',
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (_, __, ___) =>
                                                      const Icon(
                                                    Icons.image_outlined,
                                                    size: 50,
                                                    color: Colors.grey,
                                                  ),
                                                ),
                                              )
                                            : const Icon(
                                                Icons.image_outlined,
                                                size: 50,
                                                color: Colors.grey,
                                              ),
                                      ),

                                      Padding(
                                        padding: const EdgeInsets.all(12),
                                        child: InkWell(
                                          onTap: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    DetailView(report: item),
                                              ),
                                            ).then((_) {
                                              // Refresh setelah kembali dari detail
                                              fetchReports();
                                            });
                                          },
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      item.title,
                                                      style: const TextStyle(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                  ),
                                                  Container(
                                                    padding:
                                                        const EdgeInsets
                                                            .symmetric(
                                                      horizontal: 10,
                                                      vertical: 4,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color:
                                                          item.status == 'found'
                                                              ? Colors.green
                                                              : Colors.red,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              12),
                                                    ),
                                                    child: Text(
                                                      item.status
                                                          .toUpperCase(),
                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 11,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 8),
                                              Text(
                                                item.description,
                                                style: TextStyle(
                                                  color: Colors.grey.shade700,
                                                  fontSize: 13,
                                                ),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              const SizedBox(height: 10),
                                              Row(
                                                children: [
                                                  Icon(
                                                    Icons.calendar_today,
                                                    size: 14,
                                                    color:
                                                        Colors.grey.shade600,
                                                  ),
                                                  const SizedBox(width: 5),
                                                  Text(
                                                    formatDate(
                                                        item.createdAt),
                                                    style: TextStyle(
                                                      color: Colors
                                                          .grey.shade600,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}