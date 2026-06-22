import 'package:flutter/material.dart';

import 'src/app/app.dart';
import 'src/app/di/injection.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();

  runApp(const MerchantApp());
}
