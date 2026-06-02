import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class ClaimView extends StatefulWidget {
 final int reportId;      // ← tambah ini
  final String itemName;
  final String location;
  final String date;

  const ClaimView({
    super.key,
    required this.reportId, // ← tambah ini
    this.itemName = "Black Leather Wallet",
    this.location = "Subway Station",
    this.date = "Oct 24, 2023",
  });

  @override
  State<ClaimView> createState() => _ClaimViewState();
}

class _ClaimViewState extends State<ClaimView> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();

  bool _isLoading = false; // Tambahan: untuk loading state

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  // Fungsi kirim ke API
  Future<void> _submitClaim() async {
    // Validasi sederhana
    if (_nameController.text.trim().isEmpty ||
        _phoneController.text.trim().isEmpty ||
        _messageController.text.trim().isEmpty) {
      _showSnackbar("Semua field harus diisi.", isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await http.post(
        Uri.parse('http://localhost:3000/api/claims'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': _nameController.text.trim(),
          'phone': _phoneController.text.trim(),
          'message': _messageController.text.trim(),
          'itemName': widget.itemName,
          'location': widget.location,
          'date': widget.date,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        _showSnackbar("Claim berhasil dikirim! Tim kami akan menghubungi kamu.");
        _nameController.clear();
        _phoneController.clear();
        _messageController.clear();
      } else {
        _showSnackbar("Gagal mengirim claim (${response.statusCode}). Coba lagi.", isError: true);
      }
    } catch (e) {
      _showSnackbar("Terjadi kesalahan: $e", isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSnackbar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.teal,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text("Claim Item", style: TextStyle(color: Colors.black)),
        backgroundColor: const Color(0xFFF8FAFC),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Card Informasi Item ---
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.inventory_2_outlined,
                        color: Colors.blue),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.itemName,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16)),
                        Text(
                            "Found at ${widget.location} · ${widget.date}",
                            style: const TextStyle(
                                color: Colors.grey, fontSize: 12)),
                        const SizedBox(height: 4),
                        const Chip(
                            label: Text("FOUND",
                                style: TextStyle(
                                    fontSize: 10, color: Colors.teal)),
                            backgroundColor: Color(0xFFE0F2F1)),
                      ],
                    ),
                  )
                ],
              ),
            ),
            const SizedBox(height: 24),

            const Text(
              "Please fill in the form below to submit your claim. Our team will review and contact you shortly.",
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
            const SizedBox(height: 20),

            // --- Form Input ---
            _buildTextField("Full Name", "Enter your full name",
                _nameController, Icons.person_outline),
            _buildTextField(
                "Contact Number", "+1 (555) 000-0000", _phoneController,
                Icons.phone_outlined,
                keyboardType: TextInputType.phone),
            _buildTextField(
                "Message",
                "Describe how this item belongs to you...",
                _messageController,
                null,
                maxLines: 5),

            const SizedBox(height: 24),

            // --- Tombol Submit ---
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submitClaim,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : const Text("Submit Claim",
                        style:
                            TextStyle(fontSize: 16, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
      String label, String hint, TextEditingController controller,
      IconData? icon,
      {TextInputType keyboardType = TextInputType.text,
      int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            keyboardType: keyboardType,
            maxLines: maxLines,
            decoration: InputDecoration(
              hintText: hint,
              prefixIcon: icon != null ? Icon(icon, size: 20) : null,
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      BorderSide(color: Colors.grey.shade300)),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      BorderSide(color: Colors.grey.shade300)),
            ),
          ),
        ],
      ),
    );
  }
}