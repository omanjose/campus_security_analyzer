import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Hive.initFlutter();
    await Hive.openBox('userBox');
    await Hive.openBox('incidentBox');

    runApp(const CampusSecurityApp());
  } catch (e) {
    debugPrint('Error initializing app: \$e');
    runApp(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Text('Error initializing app: \$e'),
          ),
        ),
      ),
    );
  }
}