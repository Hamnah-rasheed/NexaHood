
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'join_society_screen.dart';

class SocietyVerificationScreen extends StatefulWidget {
  const SocietyVerificationScreen({super.key});

  @override
  State<SocietyVerificationScreen> createState() =>
      _SocietyVerificationScreenState();
}

class _SocietyVerificationScreenState
    extends State<SocietyVerificationScreen> {
  final TextEditingController societyCodeController =
  TextEditingController();

  static const Color beige = Color(0xFFF4F0E6);
  static const Color olive = Color(0xFF667C45);
  static const Color sage = Color(0xFFDCE3C9);
  static const Color darkGreen = Color(0xFF373D2E);

  Position? detectedPosition;
  bool isDetectingLocation = false;

  @override
  void dispose() {
    societyCodeController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: darkGreen,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> detectLocation() async {
    setState(() {
      isDetectingLocation = true;
      detectedPosition = null;
    });

    try {
      // Check whether location services are enabled.
      bool serviceEnabled =
      await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        showMessage(
          'Please turn on your phone location services.',
        );
        return;
      }

      // Check location permission.
      LocationPermission permission =
      await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        showMessage(
          'Location permission was denied. Please allow access.',
        );
        return;
      }

      if (permission == LocationPermission.deniedForever) {
        showMessage(
          'Location permission is permanently denied. Enable it in app settings.',
        );
        await Geolocator.openAppSettings();
        return;
      }

      // Get the user's current location.
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );

      if (!mounted) return;

      setState(() {
        detectedPosition = position;
      });

      showMessage(
        'Your location has been detected successfully!',
      );
    } catch (e) {
      showMessage(
        'Unable to detect location. Please try again.',
      );
    } finally {
      if (mounted) {
        setState(() {
          isDetectingLocation = false;
        });
      }
    }
  }

  void continueToNextScreen() {
    if (societyCodeController.text.trim().isEmpty &&
        detectedPosition == null) {
      showMessage(
        'Please detect your location or enter a society code.',
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const JoinSocietyScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: beige,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 450),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 22,
                vertical: 25,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // NexaHood Logo
                  Center(
                    child: Image.asset(
                      'assets/images/nexahood_icon.png',
                      width: 65,
                      height: 65,
                      fit: BoxFit.contain,
                    ),
                  ),

                  const SizedBox(height: 25),

                  // Heading
                  const Text(
                    'Find Your Neighborhood',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: darkGreen,
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Description
                  const Text(
                    'Connect with your local community by verifying '
                        'your residential society.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFF66665F),
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Location Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: sage,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              color: darkGreen,
                              size: 21,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Use My Location',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: darkGreen,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 5),

                        const Text(
                          'Find registered society near you using '
                              'your current location.',
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF62675A),
                          ),
                        ),

                        const SizedBox(height: 12),

                        Center(
                          child: ElevatedButton(
                            onPressed: isDetectingLocation
                                ? null
                                : detectLocation,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: olive,
                              foregroundColor: Colors.white,
                              disabledBackgroundColor:
                              olive.withValues(alpha: 0.6),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 10,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(9),
                              ),
                            ),
                            child: isDetectingLocation
                                ? const SizedBox(
                              height: 17,
                              width: 17,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                                : const Text(
                              'Detect My Location',
                              style: TextStyle(fontSize: 11),
                            ),
                          ),
                        ),

                        // Location detection status
                        if (detectedPosition != null) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Row(
                              children: [
                                Icon(
                                  Icons.check_circle,
                                  color: olive,
                                  size: 19,
                                ),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Location detected successfully!',
                                    style: TextStyle(
                                      color: darkGreen,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 17),

                  // OR Divider
                  const Row(
                    children: [
                      Expanded(child: Divider()),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          'OR',
                          style: TextStyle(
                            fontSize: 11,
                            color: darkGreen,
                          ),
                        ),
                      ),
                      Expanded(child: Divider()),
                    ],
                  ),

                  const SizedBox(height: 17),

                  // Society Code Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: sage,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Center(
                          child: Text(
                            'Enter Society Code',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: darkGreen,
                            ),
                          ),
                        ),

                        const SizedBox(height: 7),

                        const Text(
                          'Already have a society code? Enter it below.',
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF62675A),
                          ),
                        ),

                        const SizedBox(height: 12),

                        TextField(
                          controller: societyCodeController,
                          textCapitalization:
                          TextCapitalization.characters,
                          decoration: InputDecoration(
                            hintText: 'Enter society code',
                            hintStyle: const TextStyle(
                              fontSize: 11,
                              color: Colors.grey,
                            ),
                            filled: true,
                            fillColor: beige,
                            contentPadding:
                            const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 11,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(9),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  // Continue Button
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: continueToNextScreen,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: olive,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Continue',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
