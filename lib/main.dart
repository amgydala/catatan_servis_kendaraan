import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'providers/vehicle_provider.dart';
import 'screens/vehicle_list_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // sqflite biasa hanya jalan di Android/iOS; di desktop pakai versi FFI.
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  runApp(const CatatanServisApp());
}

class CatatanServisApp extends StatelessWidget {
  const CatatanServisApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => VehicleProvider()..load(),
      child: MaterialApp(
        title: 'Catatan Servis Kendaraan',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: Colors.indigo,
          useMaterial3: true,
        ),
        home: const VehicleListScreen(),
      ),
    );
  }
}