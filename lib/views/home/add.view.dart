import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class AddView extends StatefulWidget {
  final String token;

  const AddView({super.key, required this.token});

  @override
  State<AddView> createState() => _AddViewState();
}

class _AddViewState extends State<AddView> {
  bool isLost = true;
  bool offerReward = false;
  String? selectedCategory;
  bool isLoading = false;

  // TAMBAHAN: variabel gambar
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  final Color primaryColor = const Color(0xFF448AFF);

  final TextEditingController titleController = TextEditingController();
  final TextEditingController dateController = TextEditingController();
  final TextEditingController timeController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController contactController = TextEditingController();

  final Map<String, int> categoryMap = {
    'Electronics': 1,
    'Documents': 2,
    'Wallets': 3,
    'Clothing': 4,
    'Others': 5,
  };

  // TAMBAHAN: fungsi pilih gambar
  Future<void> _pickImage(ImageSource source) async {
    final XFile? picked = await _picker.pickImage(
      source: source,
      imageQuality: 80,
      maxWidth: 1080,
    );
    if (picked != null) {
      setState(() {
        _selectedImage = File(picked.path);
      });
    }
  }

  // TAMBAHAN: bottom sheet untuk pilih kamera atau galeri
  void _showImageSourceSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('Ambil dari Kamera'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Pilih dari Galeri'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
              if (_selectedImage != null)
                ListTile(
                  leading: const Icon(Icons.delete_outline, color: Colors.red),
                  title: const Text('Hapus Gambar',
                      style: TextStyle(color: Colors.red)),
                  onTap: () {
                    Navigator.pop(context);
                    setState(() => _selectedImage = null);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _selectDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        dateController.text =
            "${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}";
      });
    }
  }

  Future<void> _selectTime() async {
    TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (picked != null) {
      setState(() {
        timeController.text = picked.format(context);
      });
    }
  }

  Future<void> submitReport() async {
    if (titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Judul wajib diisi!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (locationController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lokasi wajib diisi!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan pilih kategori!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      const String baseUrl = 'http://localhost:3000';

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/api/reports'),
      );

      request.headers['Authorization'] = 'Bearer ${widget.token}';

      request.fields['title'] = titleController.text.trim();
      request.fields['description'] = descriptionController.text.trim();
      request.fields['location'] = locationController.text.trim();
      request.fields['status'] = isLost ? 'lost' : 'found';

      if (dateController.text.isNotEmpty) {
        request.fields['date'] = dateController.text;
      }
      if (timeController.text.isNotEmpty) {
        request.fields['time'] = timeController.text;
      }

      request.fields['contact_number'] = contactController.text.trim();
      request.fields['reward'] = offerReward.toString();
      request.fields['category_id'] = categoryMap[selectedCategory!].toString();

      // TAMBAHAN: attach gambar kalau ada
      if (_selectedImage != null) {
        request.files.add(await http.MultipartFile.fromPath(
          'image', // sesuaikan dengan field name di backend kamu
          _selectedImage!.path,
        ));
      }

      print('Token used: ${widget.token}');
      print('Sending to: $baseUrl/api/reports');
      print('Fields: ${request.fields}');

      final response = await request.send().timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('Koneksi timeout');
        },
      );

      final responseBody = await response.stream.bytesToString();
      print('Response: $responseBody');

      final data = jsonDecode(responseBody);

      if (!mounted) return;

      if (response.statusCode == 201 || response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Laporan berhasil dibuat!'),
            backgroundColor: Colors.green,
          ),
        );

        // Reset form
        titleController.clear();
        descriptionController.clear();
        locationController.clear();
        dateController.clear();
        timeController.clear();
        contactController.clear();
        setState(() {
          isLost = true;
          selectedCategory = null;
          offerReward = false;
          _selectedImage = null; // TAMBAHAN: reset gambar
        });
      } else if (response.statusCode == 401) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sesi habis, silakan login kembali'),
            backgroundColor: Colors.orange,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data['message'] ?? 'Gagal membuat laporan'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      debugPrint('ERROR: $e');
      if (!mounted) return;

      String errorMessage = 'Terjadi kesalahan';
      if (e is SocketException) {
        errorMessage = 'Tidak dapat terhubung ke server';
      } else {
        errorMessage = 'Error: ${e.toString()}';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    dateController.dispose();
    timeController.dispose();
    locationController.dispose();
    descriptionController.dispose();
    contactController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F8FA),
        elevation: 0,
        title: const Text(
          'Report Item',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // TAMBAHAN: Upload Image Area — sekarang bisa diklik
            GestureDetector(
              onTap: _showImageSourceSheet,
              child: Container(
                width: double.infinity,
                height: 150,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: _selectedImage != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.file(_selectedImage!, fit: BoxFit.cover),
                            Positioned(
                              top: 8,
                              right: 8,
                              child: GestureDetector(
                                onTap: () =>
                                    setState(() => _selectedImage = null),
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: Colors.black54,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.close,
                                      color: Colors.white, size: 16),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.camera_alt_outlined,
                              color: Colors.grey[600], size: 32),
                          const SizedBox(height: 8),
                          Text('Upload Image',
                              style: TextStyle(
                                  color: Colors.grey[700],
                                  fontWeight: FontWeight.w500)),
                          const SizedBox(height: 4),
                          Text('Max file size: 5MB',
                              style: TextStyle(
                                  color: Colors.grey[500], fontSize: 12)),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 20),

            _buildLabel('Item Status'),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => setState(() => isLost = true),
                    icon: Icon(
                      isLost
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      color: isLost ? primaryColor : Colors.grey,
                    ),
                    label: const Text('Lost'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: isLost ? primaryColor : Colors.black,
                      backgroundColor: isLost
                          ? const Color(0x0D448AFF)
                          : Colors.white,
                      side: BorderSide(
                          color: isLost ? primaryColor : Colors.grey.shade300),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => setState(() => isLost = false),
                    icon: Icon(
                      !isLost
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      color: !isLost ? primaryColor : Colors.grey,
                    ),
                    label: const Text('Found'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: !isLost ? primaryColor : Colors.black,
                      backgroundColor: !isLost
                          ? const Color(0x0D448AFF)
                          : Colors.white,
                      side: BorderSide(
                          color:
                              !isLost ? primaryColor : Colors.grey.shade300),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            _buildLabel('Item Name'),
            _buildTextField(
                controller: titleController,
                hintText: 'e.g. Black Leather Wallet'),
            const SizedBox(height: 16),

            _buildLabel('Category'),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: selectedCategory,
                  hint: Row(
                    children: [
                      Icon(Icons.grid_view_rounded,
                          color: Colors.grey[600], size: 20),
                      const SizedBox(width: 10),
                      Text('Select category',
                          style: TextStyle(color: Colors.grey[500])),
                    ],
                  ),
                  isExpanded: true,
                  icon: const Icon(Icons.keyboard_arrow_down),
                  items: <String>[
                    'Electronics',
                    'Documents',
                    'Wallets',
                    'Clothing',
                    'Others'
                  ]
                      .map((String value) => DropdownMenuItem<String>(
                          value: value, child: Text(value)))
                      .toList(),
                  onChanged: (newValue) =>
                      setState(() => selectedCategory = newValue),
                ),
              ),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('Date'),
                      GestureDetector(
                        onTap: _selectDate,
                        child: AbsorbPointer(
                          child: _buildTextField(
                              controller: dateController,
                              hintText: 'DD/MM/YYYY',
                              prefixIcon: Icons.calendar_today_outlined),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('Time'),
                      GestureDetector(
                        onTap: _selectTime,
                        child: AbsorbPointer(
                          child: _buildTextField(
                              controller: timeController,
                              hintText: '--:--',
                              prefixIcon: Icons.access_time),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            _buildLabel('Location'),
            _buildTextField(
                controller: locationController,
                hintText: 'provide location',
                prefixIcon: Icons.location_on_outlined),
            const SizedBox(height: 16),

            _buildLabel('Description'),
            _buildTextField(
                controller: descriptionController,
                hintText: 'Describe the item...',
                maxLines: 4),
            const SizedBox(height: 16),

            _buildLabel('Contact Number (Optional)'),
            _buildTextField(
                controller: contactController,
                hintText: '+62 800-000-00',
                prefixIcon: Icons.phone_outlined,
                keyboardType: TextInputType.phone),
            const SizedBox(height: 16),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildLabel('Offer Reward'),
                Switch(
                  value: offerReward,
                  onChanged: (value) => setState(() => offerReward = value),
                  activeColor: primaryColor,
                ),
              ],
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: isLoading ? null : submitReport,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                child: isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text('Submit Report',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(text,
          style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800])),
    );
  }

  Widget _buildTextField({
    required String hintText,
    TextEditingController? controller,
    IconData? prefixIcon,
    IconData? suffixIcon,
    Color? suffixIconColor,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
        fillColor: Colors.white,
        filled: true,
        prefixIcon: prefixIcon != null
            ? Icon(prefixIcon, color: Colors.grey[600], size: 20)
            : null,
        suffixIcon: suffixIcon != null
            ? Icon(suffixIcon,
                color: suffixIconColor ?? Colors.grey[600], size: 20)
            : null,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: primaryColor, width: 1.5),
        ),
      ),
    );
  }
}