import 'package:flutter/material.dart';
import 'package:lost_links/models/report.model.dart';
import 'package:lost_links/views/home/claim.view.dart';

class DetailView extends StatefulWidget {
  final ReportModel report;
  const DetailView({super.key, required this.report});

  @override
  State<DetailView> createState() => _DetailViewState();
}

class _DetailViewState extends State<DetailView> {
  final Color primaryColor = const Color(0xFF448AFF);

  @override
  Widget build(BuildContext context) {
    final double imageHeight = MediaQuery.of(context).size.height * 0.35;

    final String title = widget.report.title;
    final String description = widget.report.description;
    final String location = widget.report.location;
    final String status = widget.report.status;
    final String? image = widget.report.image;
    final String createdAt = widget.report.createdAt.length >= 10
        ? widget.report.createdAt.substring(0, 10)
        : widget.report.createdAt;
    final bool isLost = status.toLowerCase() == 'lost';

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: imageHeight,
            child: Stack(
              fit: StackFit.expand,
              children: [
                image != null
                    ? Image.network(
                        'http://localhost:3000/uploads/$image',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            Image.network(
                          'https://images.unsplash.com/photo-1627123424574-724758594e93?q=80&w=1000&auto=format&fit=crop',
                          fit: BoxFit.cover,
                        ),
                      )
                    : Image.network(
                        'https://images.unsplash.com/photo-1627123424574-724758594e93?q=80&w=1000&auto=format&fit=crop',
                        fit: BoxFit.cover,
                      ),
                Container(color: Colors.black.withValues(alpha: 0.2)),
              ],
            ),
          ),

          // Tombol Back
          Positioned(
            top: 40,
            left: 16,
            right: 16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CircleAvatar(
                  backgroundColor: Colors.black,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ],
            ),
          ),

          // Label Status
          Positioned(
            top: imageHeight - 50,
            right: 24,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: isLost ? const Color(0xFFEF4444) : Colors.green,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                isLost ? 'Lost' : 'Found',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),

          // Konten Detail
          Positioned(
            top: imageHeight - 20,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(28),
                  topRight: Radius.circular(28),
                ),
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(28),
                  topRight: Radius.circular(28),
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                            const SizedBox(height: 12),

                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.location_on_outlined,
                                    color: primaryColor, size: 20),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    location,
                                    style: const TextStyle(
                                        color: Colors.grey, fontSize: 14),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                const Text('•',
                                    style: TextStyle(
                                        color: Colors.grey, fontSize: 14)),
                                const SizedBox(width: 10),
                                const Icon(Icons.calendar_today_outlined,
                                    color: Colors.grey, size: 18),
                                const SizedBox(width: 6),
                                Text(
                                  createdAt,
                                  style: const TextStyle(
                                      color: Colors.grey, fontSize: 14),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),

                            const Text(
                              'Description',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                            const SizedBox(height: 8),

                            Text(
                              description,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.only(
                          left: 24, right: 24, bottom: 24, top: 12),
                      child: SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () {
                             Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => ClaimView(
                reportId: widget.report.id,
                itemName: widget.report.title,
                location: widget.report.location,
                date: createdAt,
              )));
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0XFF448AFF),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Claim Mine',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}