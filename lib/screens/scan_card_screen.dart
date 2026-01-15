import 'dart:io';
import 'package:demo_visiting_card_scanner/screens/full_camera_screen.dart';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import '../services/ocr_service.dart';
import '../services/card_parser.dart';
import '../models/visiting_card_model.dart';

class ScanCardScreen extends StatefulWidget {
  const ScanCardScreen({super.key});

  @override
  State<ScanCardScreen> createState() => _ScanCardScreenState();
}

class _ScanCardScreenState extends State<ScanCardScreen> {
  CameraController? controller;
  bool isProcessing = false;
  VisitingCardModel? card;

  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController phoneCtrl = TextEditingController();
  final TextEditingController emailCtrl = TextEditingController();
  final TextEditingController websiteCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    initCamera();
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    phoneCtrl.dispose();
    emailCtrl.dispose();
    websiteCtrl.dispose();
    controller?.dispose();
    super.dispose();
  }

  Future<void> initCamera() async {
    final cameras = await availableCameras();
    controller = CameraController(cameras.first, ResolutionPreset.high);
    await controller!.initialize();
    setState(() {});
  }

  Future<void> captureCard() async {
    if (controller == null || isProcessing) return;

    setState(() => isProcessing = true);

    final file = await controller!.takePicture();
    File image = File(file.path);

    String rawText = await OCRService.extractText(image);
    card = CardParser.parse(rawText);

    // ✅ Fill controllers for editing
    nameCtrl.text = card?.name ?? '';
    phoneCtrl.text = card?.phone ?? '';
    emailCtrl.text = card?.email ?? '';
    websiteCtrl.text = card?.website ?? '';

    setState(() => isProcessing = false);
  }

  @override
  Widget build(BuildContext context) {
    if (controller == null || !controller!.value.isInitialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text(
          "Visiting Card Scanner",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: Colors.indigo,
        elevation: 0,
      ),
      body: Column(
        children: [
          const SizedBox(height: 12),

          const SizedBox(height: 12),

          if (isProcessing)
            const Padding(
              padding: EdgeInsets.all(12),
              child: CircularProgressIndicator(),
            ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(children: [if (card != null) buildResult()]),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: isProcessing
                    ? null
                    : () async {
                        final image = await Navigator.push<File>(
                          context,
                          MaterialPageRoute(builder: (_) => FullCameraScreen()),
                        );

                        if (image == null) return;

                        setState(() => isProcessing = true);

                        String rawText = await OCRService.extractText(image);
                        card = CardParser.parse(rawText);

                        nameCtrl.text = card?.name ?? '';
                        phoneCtrl.text = card?.phone ?? '';
                        emailCtrl.text = card?.email ?? '';
                        websiteCtrl.text = card?.website ?? '';

                        setState(() => isProcessing = false);
                      },

                label: const Text(
                  "SCAN VISITING CARD",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildResult() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Card(
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Review & Edit Details",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const Divider(height: 24),

              _editableField(Icons.person, "Name", nameCtrl),
              _editableField(
                Icons.phone,
                "Phone",
                phoneCtrl,
                keyboard: TextInputType.phone,
              ),
              _editableField(
                Icons.email,
                "Email",
                emailCtrl,
                keyboard: TextInputType.emailAddress,
              ),
              _editableField(Icons.language, "Website", websiteCtrl),

              const SizedBox(height: 12),

              // Optional confirm button
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () {
                    // Update model with edited data
                    card!
                      ..name = nameCtrl.text.trim()
                      ..phone = phoneCtrl.text.trim()
                      ..email = emailCtrl.text.trim()
                      ..website = websiteCtrl.text.trim();

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Details updated")),
                    );
                  },
                  icon: const Icon(Icons.check_circle, color: Colors.green),
                  label: const Text(
                    "CONFIRM",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _editableField(
    IconData icon,
    String label,
    TextEditingController controller, {
    TextInputType keyboard = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: keyboard,
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.indigo),
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}
