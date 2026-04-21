import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key});

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {

  TextEditingController contact1 = TextEditingController();
  TextEditingController contact2 = TextEditingController();
  TextEditingController contact3 = TextEditingController();
  TextEditingController policeContact = TextEditingController(); // 🔥 अलग police

  Future<void> saveContacts() async {

    final prefs = await SharedPreferences.getInstance();

    // ✅ 3 family contacts
    await prefs.setString("c1", contact1.text);
    await prefs.setString("c2", contact2.text);

    // 🔥 IMPORTANT TRICK:
    // c3 में police number store करेंगे ताकि HomeScreen change ना करना पड़े
    await prefs.setString("c3", policeContact.text.isNotEmpty
        ? policeContact.text
        : contact3.text);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Contacts Saved Successfully")),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Emergency Contacts"),
        backgroundColor: Colors.pink,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(

          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            // 👨‍👩‍👧 FAMILY SECTION
            const Text(
              "👨‍👩‍👧 Family Contacts",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: contact1,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: "Family Contact 1",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: contact2,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: "Family Contact 2",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: contact3,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: "Family Contact 3",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 30),

            // 🚓 POLICE SECTION (HIGHLIGHTED)
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                border: Border.all(color: Colors.red),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  const Text(
                    "🚨 Police / Emergency Contact",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),

                  const SizedBox(height: 10),

                  TextField(
                    controller: policeContact,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: "Enter Police Number (100)",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // 💾 SAVE BUTTON
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: saveContacts,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pink,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                child: const Text(
                  "Save Contacts",
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),

          ],
        ),
      ),
    );
  }
}