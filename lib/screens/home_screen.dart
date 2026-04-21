import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'contact_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  GoogleMapController? mapController;
  LatLng currentPosition = const LatLng(20.5937, 78.9629);

  Timer? trackingTimer;

  @override
  void initState() {
    super.initState();
    getLocation();
  }

  // 📍 Get Location
  Future<void> getLocation() async {
    await Permission.location.request();

    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);

    setState(() {
      currentPosition = LatLng(position.latitude, position.longitude);
    });

    mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(currentPosition, 16),
    );
  }

  // 📩 SEND LOCATION (SMS OPEN)
  Future<void> sendLocation() async {
    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.bestForNavigation);

    String link =
        "https://www.google.com/maps?q=${position.latitude},${position.longitude}";

    String message = "📍 My Location:\n$link";

    final prefs = await SharedPreferences.getInstance();
    List<String> contacts = [
      prefs.getString("c1") ?? "",
      prefs.getString("c2") ?? "",
      prefs.getString("c3") ?? "",
      prefs.getString("police") ?? ""
    ];

    for (String contact in contacts) {
      if (contact.isNotEmpty) {
        final Uri smsUri = Uri.parse(
          "sms:$contact?body=${Uri.encodeComponent(message)}",
        );

        await launchUrl(smsUri);
      }
    }
  }

  // 🚨 SOS
  Future<void> sendSOS() async {
    await sendLocation();
  }

  // 🔥 TRACK ME (INSTANT + EVERY 1 MIN)
  void startTracking() async {
    await Permission.location.request();

    trackingTimer?.cancel();

    // 🔥 1️⃣ INSTANT SEND (जैसे ही क्लिक करे)
    await sendLocation();

    // 🔥 2️⃣ EVERY 1 MINUTE
    trackingTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
      sendLocation();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("📡 Live Tracking Started")),
    );
  }

  // 🛑 STOP
  void stopTracking() {
    trackingTimer?.cancel();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("⛔ Tracking Stopped")),
    );
  }

  @override
  void dispose() {
    trackingTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 🌍 MAP
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: currentPosition,
              zoom: 14,
            ),
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            onMapCreated: (controller) {
              mapController = controller;
            },
          ),

          // 🔝 TOP BAR
          Positioned(
            top: 40,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Text("📍 Your Location"),
                ),

                FloatingActionButton(
                  mini: true,
                  backgroundColor: Colors.pink,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ContactScreen(),
                      ),
                    );
                  },
                  child: const Icon(Icons.contact_phone),
                ),
              ],
            ),
          ),

          // 📍 Locate
          Positioned(
            bottom: 120,
            left: 20,
            child: FloatingActionButton(
              backgroundColor: Colors.pink,
              onPressed: getLocation,
              child: const Icon(Icons.my_location),
            ),
          ),

          // 🔥 TRACK ME
          Positioned(
            bottom: 60,
            left: MediaQuery.of(context).size.width / 2 - 120,
            child: FloatingActionButton(
              backgroundColor: Colors.blue,
              onPressed: startTracking,
              child: const Icon(Icons.share_location),
            ),
          ),

          // 🚨 SOS
          Positioned(
            bottom: 60,
            left: MediaQuery.of(context).size.width / 2 - 35,
            child: GestureDetector(
              onTap: sendSOS,
              child: Container(
                height: 70,
                width: 70,
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.warning, color: Colors.white),
              ),
            ),
          ),

          // 🛑 STOP
          Positioned(
            bottom: 60,
            left: MediaQuery.of(context).size.width / 2 + 50,
            child: FloatingActionButton(
              backgroundColor: Colors.black,
              onPressed: stopTracking,
              child: const Icon(Icons.stop),
            ),
          ),
        ],
      ),
    );
  }
}