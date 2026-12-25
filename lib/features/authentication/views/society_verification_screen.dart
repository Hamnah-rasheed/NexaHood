import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geocoding/geocoding.dart';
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
  final Geocoding geocoding = Geocoding();
  static const Color beige = Color(0xFFF4F0E6);
  static const Color olive = Color(0xFF667C45);
  static const Color sage = Color(0xFFDCE3C9);
  static const Color darkGreen = Color(0xFF373D2E);

  Position? detectedPosition;
  String? detectedAddress;
  String? detectedArea;

  bool isDetectingLocation = false;
  bool isCheckingSociety = false;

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

  // Detect the device's actual GPS location.
  Future<void> detectLocation() async {
    if (isDetectingLocation) return;

    setState(() {
      isDetectingLocation = true;
      detectedPosition = null;
      detectedAddress = null;
      detectedArea = null;
    });

    try {
      // Check whether location services are enabled.
      final bool serviceEnabled =
      await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        showMessage('Please turn on your phone location services.');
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

      // Get the current GPS coordinates.
      final Position position =
      await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );

      // Print GPS details for debugging.
      debugPrint('========== NEXAHOOD GPS ==========');
      debugPrint('Latitude: ${position.latitude}');
      debugPrint('Longitude: ${position.longitude}');
      debugPrint('Accuracy: ${position.accuracy} metres');
      debugPrint('==================================');

      if (!mounted) return;

      setState(() {
        detectedPosition = position;
      });

      // Convert GPS coordinates into a readable address.
      try {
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

          // Remove empty and duplicate address parts.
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
    } catch (e) {
      debugPrint('GPS detection error: $e');

      showMessage('Unable to detect location. Please try again.');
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
                          'Find your current area and nearby society.',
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

                        // Detected location details
                        if (detectedPosition != null) ...[
                          const SizedBox(height: 15),

                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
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

                                const SizedBox(height: 12),

                                const Text(
                                  'DETECTED ADDRESS',
                                  style: TextStyle(
                                    color: olive,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 5),

                                Text(
                                  detectedAddress ??
                                      'Address is unavailable.',
                                  style: const TextStyle(
                                    color: darkGreen,
                                    fontSize: 12,
                                    height: 1.5,
                                  ),
                                ),

                                if (detectedArea != null) ...[
                                  const SizedBox(height: 12),

                                  const Text(
                                    'NEARBY AREA',
                                    style: TextStyle(
                                      color: olive,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),

                                  const SizedBox(height: 5),

                                  Text(
                                    detectedArea!,
                                    style: const TextStyle(
                                      color: darkGreen,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],

                                const SizedBox(height: 12),

                                const Divider(height: 1),

                                const SizedBox(height: 9),

                                const Row(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      Icons.info_outline,
                                      size: 15,
                                      color: Colors.grey,
                                    ),
                                    SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        'Your housing society has not yet '
                                            'been verified. We will match it '
                                            'with registered societies.',
                                        style: TextStyle(
                                          color: Colors.grey,
                                          fontSize: 10,
                                          height: 1.4,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 17),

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

                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: isCheckingSociety
                          ? null
                          : continueToNextScreen,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: olive,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor:
                        olive.withValues(alpha: 0.6),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: isCheckingSociety
                          ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                          : const Text(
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