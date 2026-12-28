import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geocoding/geocoding.dart';
import 'package:flutter/foundation.dart';

import '../models/society_info.dart';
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
  String? detectedAddress;
  String? detectedArea;

  bool isDetectingLocation = false;
  bool isCheckingSociety = false;
  String verificationMethod = 'location';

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

  String getValue(List<String?> values) {
    for (final value in values) {
      if (value != null && value.trim().isNotEmpty) {
        return value.trim();
      }
    }
    return '';
  }

  // Verify a society using the code entered by the resident.
  Future<void> verifySocietyCode() async {
    final String enteredCode =
    societyCodeController.text.trim().toUpperCase();

    if (enteredCode.isEmpty) {
      showMessage('Please enter your society code.');
      return;
    }

    if (isCheckingSociety) return;

    setState(() {
      isCheckingSociety = true;
    });

    try {
      showMessage('Verifying society code...');

      // Assumption: each society document has a String field named societyCode.
      // Store society codes in uppercase in Firestore.
      final snapshot = await FirebaseFirestore.instance
          .collection('societies')
          .where('societyCode', isEqualTo: enteredCode)
          .limit(1)
          .get();

      if (!mounted) return;

      if (snapshot.docs.isEmpty) {
        showMessage('Invalid society code. Please check and try again.');
        return;
      }

      final doc = snapshot.docs.first;
      final data = doc.data();

      if (data['isActive'] != true) {
        showMessage('This society is currently inactive.');
        return;
      }

      final dynamic latitudeValue = data['latitude'];
      final dynamic longitudeValue = data['longitude'];
      final dynamic radiusValue = data['radius'];

      // SocietyInfo requires these location fields. They are still needed
      // by the next screen even when the resident verifies with a code.
      if (latitudeValue is! num ||
          longitudeValue is! num ||
          radiusValue is! num ||
          radiusValue <= 0) {
        showMessage(
          'This society is missing valid location details. Please contact the administrator.',
        );
        return;
      }

      final SocietyInfo society = SocietyInfo(
        societyId: doc.id,
        societyName: (data['societyName'] ?? doc.id).toString(),
        societyAddress: (data['address'] ?? '').toString(),
        latitude: latitudeValue.toDouble(),
        longitude: longitudeValue.toDouble(),
        radius: radiusValue.toDouble(),
      );

      debugPrint('SOCIETY CODE VERIFIED: ${society.societyName}');

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => JoinSocietyScreen(society: society),
        ),
      );
    } catch (e, stackTrace) {
      debugPrint('Society code verification error: $e');
      debugPrint('Society code stack trace: $stackTrace');

      if (mounted) {
        showMessage('Could not verify society code. Please try again.');
      }
    } finally {
      if (mounted) {
        setState(() {
          isCheckingSociety = false;
        });
      }
    }
  }

  // Continue with only the method explicitly selected by the resident.
  Future<void> handleContinue() async {
    if (verificationMethod == 'code') {
      await verifySocietyCode();
    } else {
      await continueToNextScreen();
    }
  }

  // Detect the device's actual location.
  Future<void> detectLocation() async {
    if (isDetectingLocation) return;

    setState(() {
      isDetectingLocation = true;
      detectedPosition = null;
      detectedAddress = null;
      detectedArea = null;
    });

    try {
      Position position;

      if (kIsWeb) {
        // On Web, let the browser handle the location permission prompt.
        // WebSettings is important here: it configures the browser's
        // Geolocation API (including cache age and timeout).
        position = await Geolocator.getCurrentPosition(
          locationSettings: WebSettings(
            accuracy: LocationAccuracy.high,
            maximumAge: Duration(seconds: 0),
            timeLimit: Duration(seconds: 45),
          ),
        );
      } else {
        // Android / iOS: check device location services and permissions.
        final bool serviceEnabled =
        await Geolocator.isLocationServiceEnabled();

        if (!serviceEnabled) {
          showMessage('Please turn on your phone location services.');
          return;
        }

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

        position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 30),
          ),
        );
      }

      debugPrint('========== NEXAHOOD GPS ==========');
      debugPrint('Latitude: ${position.latitude}');
      debugPrint('Longitude: ${position.longitude}');
      debugPrint('Accuracy: ${position.accuracy} metres');
      debugPrint('==================================');

      if (!mounted) return;

      setState(() {
        detectedPosition = position;
      });

      // The geocoding package is used only on Android / iOS.
      if (kIsWeb) {
        setState(() {
          detectedArea = null;
          detectedAddress =
          '${position.latitude}, ${position.longitude}';
        });

        showMessage('Your location was detected successfully!');
      } else {
        try {
          final Geocoding geocoding = Geocoding();

          final List<Placemark> placemarks =
          await geocoding.placemarkFromCoordinates(
            position.latitude,
            position.longitude,
          ).timeout(const Duration(seconds: 15));

          if (placemarks.isNotEmpty) {
            final Placemark place = placemarks.first;

            final String area = getValue([
              place.subLocality,
              place.locality,
              place.subAdministrativeArea,
              place.administrativeArea,
            ]);

            final List<String> addressParts = [
              place.name ?? '',
              place.street ?? '',
              place.subLocality ?? '',
              place.locality ?? '',
              place.subAdministrativeArea ?? '',
              place.administrativeArea ?? '',
              place.postalCode ?? '',
              place.country ?? '',
            ];

            final List<String> uniqueParts = [];

            for (final String part in addressParts) {
              final String value = part.trim();

              if (value.isNotEmpty &&
                  !uniqueParts.any(
                        (existing) =>
                    existing.toLowerCase() == value.toLowerCase(),
                  )) {
                uniqueParts.add(value);
              }
            }

            if (!mounted) return;

            setState(() {
              detectedArea = area.isEmpty ? null : area;
              detectedAddress = uniqueParts.isEmpty
                  ? '${position.latitude}, ${position.longitude}'
                  : uniqueParts.join(', ');
            });

            showMessage('Your location and address were detected!');
          } else {
            showMessage(
              'GPS detected your location, but the address is unavailable.',
            );
          }
        } catch (e) {
          debugPrint('Geocoding error: $e');
          showMessage(
            'GPS detected your location, but the address could not be retrieved.',
          );
        }
      }
    } catch (e, stackTrace) {
      debugPrint('GPS detection error: $e');
      debugPrint('GPS stack trace: $stackTrace');

      if (kIsWeb) {
        showMessage('Browser location error: $e');
      } else {
        showMessage('Unable to detect location: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          isDetectingLocation = false;
        });
      }
    }
  }

  // Match the resident's GPS coordinates with registered societies.
  Future<void> continueToNextScreen() async {
    if (detectedPosition == null) {
      showMessage('Please detect your location first.');
      return;
    }

    if (isCheckingSociety) return;

    setState(() {
      isCheckingSociety = true;
    });

    try {
      showMessage('Checking your society...');

      final double residentLatitude = detectedPosition!.latitude;
      final double residentLongitude = detectedPosition!.longitude;

      debugPrint('========== NEXAHOOD SOCIETY CHECK ==========');
      debugPrint('Resident latitude: $residentLatitude');
      debugPrint('Resident longitude: $residentLongitude');

      // Fetch all society documents first. We check isActive in Dart so
      // the console shows whether a document is missing/wrong on that field.
      final snapshot = await FirebaseFirestore.instance
          .collection('societies')
          .get();

      debugPrint('Society documents fetched: ${snapshot.docs.length}');

      if (snapshot.docs.isEmpty) {
        showMessage(
          'No society documents were found in the societies collection.',
        );
        return;
      }

      SocietyInfo? matchedSociety;
      String? nearestSocietyName;
      double nearestDistance = double.infinity;
      double matchedDistance = double.infinity;
      double? nearestRadius;
      int activeSocietyCount = 0;
      int validSocietyCount = 0;

      for (final doc in snapshot.docs) {
        final data = doc.data();

        final String societyName =
        (data['societyName'] ?? doc.id).toString();
        final dynamic activeValue = data['isActive'];

        debugPrint(
          'Document: ${doc.id} | '
              'Name: $societyName | isActive: $activeValue | '
              'latitude: ${data['latitude']} | '
              'longitude: ${data['longitude']} | '
              'radius: ${data['radius']}',
        );

        // Only active societies can be matched.
        if (activeValue != true) {
          debugPrint('Skipping $societyName because isActive is not true.');
          continue;
        }
        activeSocietyCount++;

        final dynamic latitudeValue = data['latitude'];
        final dynamic longitudeValue = data['longitude'];
        final dynamic radiusValue = data['radius'];

        if (latitudeValue is! num ||
            longitudeValue is! num ||
            radiusValue is! num ||
            radiusValue <= 0) {
          debugPrint(
            'Skipping $societyName: latitude, longitude, or radius '
                'is missing or is not a Number.',
          );
          continue;
        }

        final double societyLatitude = latitudeValue.toDouble();
        final double societyLongitude = longitudeValue.toDouble();
        final double radius = radiusValue.toDouble();

        validSocietyCount++;

        final double distance = Geolocator.distanceBetween(
          residentLatitude,
          residentLongitude,
          societyLatitude,
          societyLongitude,
        );

        debugPrint(
          'Distance to $societyName: '
              '${distance.toStringAsFixed(2)} metres; '
              'allowed radius: $radius metres',
        );

        if (distance < nearestDistance) {
          nearestDistance = distance;
          nearestSocietyName = societyName;
          nearestRadius = radius;
        }

        if (distance <= radius && distance < matchedDistance) {
          matchedDistance = distance;
          matchedSociety = SocietyInfo(
            societyId: doc.id,
            societyName: societyName,
            societyAddress: (data['address'] ?? '').toString(),
            latitude: societyLatitude,
            longitude: societyLongitude,
            radius: radius,
          );
        }
      }

      debugPrint('Active societies: $activeSocietyCount');
      debugPrint('Valid active societies: $validSocietyCount');

      if (!mounted) return;

      if (activeSocietyCount == 0) {
        showMessage(
          'No active societies found. Check isActive is Boolean true.',
        );
        return;
      }

      if (validSocietyCount == 0) {
        showMessage(
          'Active societies were found, but their coordinates or radius '
              'are missing or have the wrong type.',
        );
        return;
      }

      if (matchedSociety == null) {
        final String nearestDetails = nearestSocietyName == null
            ? ''
            : ' Nearest: $nearestSocietyName, '
            '${nearestDistance.toStringAsFixed(0)} m away '
            '(radius: ${nearestRadius?.toStringAsFixed(0)} m).';

        debugPrint(
          'No society matched. Nearest society: $nearestSocietyName; '
              'distance: $nearestDistance; radius: $nearestRadius',
        );

        showMessage('No registered society covers your location.$nearestDetails');
        return;
      }

      debugPrint('MATCHED SOCIETY: ${matchedSociety.societyName}');
      debugPrint('============================================');

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => JoinSocietyScreen(
            society: matchedSociety!,
          ),
        ),
      );
    } catch (e, stackTrace) {
      debugPrint('Society verification error: $e');
      debugPrint('Society verification stack trace: $stackTrace');

      if (mounted) {
        showMessage('Society verification failed: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          isCheckingSociety = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool usingLocation = verificationMethod == 'location';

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
                  Center(
                    child: Image.asset(
                      'assets/images/nexahood_icon.png',
                      width: 65,
                      height: 65,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 25),
                  const Text(
                    'Find Your Neighborhood',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: darkGreen,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Choose one of the following methods to verify your residential society.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFF66665F),
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 25),

                  // Explicit verification-method choice.
                  _buildMethodChoice(
                    title: 'Use Current Location',
                    subtitle: 'Find your society using your device location.',
                    icon: Icons.my_location,
                    selected: usingLocation,
                    onTap: () {
                      setState(() {
                        verificationMethod = 'location';
                        societyCodeController.clear();
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  _buildMethodChoice(
                    title: 'Use Society Code',
                    subtitle: 'Enter the code provided by your housing society.',
                    icon: Icons.domain,
                    selected: !usingLocation,
                    onTap: () {
                      setState(() {
                        verificationMethod = 'code';
                        detectedPosition = null;
                        detectedAddress = null;
                        detectedArea = null;
                      });
                    },
                  ),
                  const SizedBox(height: 20),

                  // Show only the controls for the selected method.
                  if (usingLocation) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: sage,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Verify Using Your Location',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: darkGreen,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Allow location access so NexaHood can find a registered society near you.',
                            style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF62675A),
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 14),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: isDetectingLocation
                                  ? null
                                  : detectLocation,
                              icon: isDetectingLocation
                                  ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                                  : const Icon(Icons.location_searching),
                              label: Text(
                                isDetectingLocation
                                    ? 'Detecting location...'
                                    : detectedPosition == null
                                    ? 'Detect My Location'
                                    : 'Detect Location Again',
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: olive,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 13,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(9),
                                ),
                              ),
                            ),
                          ),
                          if (detectedPosition != null) ...[
                            const SizedBox(height: 14),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Row(
                                    children: [
                                      Icon(
                                        Icons.check_circle,
                                        color: olive,
                                        size: 19,
                                      ),
                                      SizedBox(width: 7),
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
                                  const SizedBox(height: 10),
                                  const Text(
                                    'DETECTED ADDRESS / COORDINATES',
                                    style: TextStyle(
                                      color: olive,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    detectedAddress ?? 'Address unavailable.',
                                    style: const TextStyle(
                                      color: darkGreen,
                                      fontSize: 12,
                                      height: 1.5,
                                    ),
                                  ),
                                  if (detectedArea != null) ...[
                                    const SizedBox(height: 10),
                                    Text(
                                      'Nearby area: $detectedArea',
                                      style: const TextStyle(
                                        color: darkGreen,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 10),
                                  const Text(
                                    'Your society will be matched against registered society locations when you continue.',
                                    style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 10,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ] else ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: sage,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Enter Your Society Code',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: darkGreen,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Enter the unique code shared by your housing society. Location permission is not needed for this option.',
                            style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF62675A),
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 13),
                          TextField(
                            controller: societyCodeController,
                            textCapitalization: TextCapitalization.characters,
                            autocorrect: false,
                            decoration: InputDecoration(
                              hintText: 'e.g. BHR123',
                              filled: true,
                              fillColor: beige,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 13,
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
                  ],

                  const SizedBox(height: 25),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: isCheckingSociety || isDetectingLocation
                          ? null
                          : handleContinue,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: olive,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: olive.withValues(alpha: 0.6),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: isCheckingSociety
                          ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                          : Text(
                        usingLocation
                            ? 'Find My Society'
                            : 'Verify Society Code',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: TextButton(
                      onPressed: () => Navigator.maybePop(context),
                      child: const Text(
                        'Back',
                        style: TextStyle(color: darkGreen),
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

  Widget _buildMethodChoice({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(13),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? sage : Colors.white,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: selected ? olive : const Color(0xFFD8D8D0),
            width: selected ? 1.7 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: darkGreen, size: 23),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: darkGreen,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Color(0xFF62675A),
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? olive : Colors.grey,
            ),
          ],
        ),
      ),
    );
  }
}
