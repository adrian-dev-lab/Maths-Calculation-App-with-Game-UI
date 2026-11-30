import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  final VoidCallback onBack;

  const PrivacyPolicyScreen({super.key, required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF150A21),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          tooltip: 'Back',
          onPressed: onBack,
          icon: const Icon(Icons.arrow_back),
        ),
        title: const Text('Privacy Policy'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(24, 12, 24, 40),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 900),
              child: SelectionArea(
                child: Text(
                  '''Maths Genius Academy (MGA) Privacy Policy

Effective date: November 2, 2026

MGA is a children's mathematics practice app for Android, iPhone, iPad, and Windows. We designed it to work without an account, advertising, analytics, location access, camera access, or microphone access.

Information stored on the device

MGA stores the profile name entered in the app, practice settings, and practice history locally within the app's storage on the user's device. Practice history can include generated number or bead sequences, answers, dates, duration, speed, display mode, operation, and selected voice gender. This information is used only to provide the app's practice and history features.

Data collection and sharing

MGA does not send this locally stored information to the developer or to an MGA server. MGA does not sell personal information and does not contain advertising or behavioral tracking SDKs.

Exports

A user may choose to export practice history as CSV, Excel, or PDF. The file is created on the device and is shared only through the destination selected by the user in the operating system's save or share interface. The user and the selected destination are responsible for the exported copy.

Text-to-speech

MGA uses the device's installed text-to-speech service to read generated numbers. MGA sends only the number text needed for speech to that system service. Availability and processing depend on the text-to-speech engine selected on the device.

Children's privacy

MGA does not require an account and does not intentionally collect or transmit personal information from children. A parent or guardian should choose a non-identifying profile name.

Data deletion

On Android, locally stored MGA data can be removed by clearing MGA's storage in Android Settings or uninstalling the app. On iPhone and iPad, deleting the app removes its local app container; choosing Offload App may retain documents and data, so use Delete App when removal is intended. On Windows, uninstall MGA and delete the MGA folder under the current user's AppData/Roaming/Maths Genius Academy folder when complete deletion is required. Exported CSV, Excel, or PDF files are separate copies and must be deleted from every location where the user saved or shared them.

Changes and contact

This policy will be updated when the app's data practices change. For privacy questions, contact Maths Genius Academy through the developer contact shown on MGA's official app-store listing.''',
                  style: TextStyle(
                    color: Color(0xFFE8E5F1),
                    fontSize: 15,
                    height: 1.55,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
