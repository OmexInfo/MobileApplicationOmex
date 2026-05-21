import 'package:flutter/material.dart';
import 'package:mundra_bonded/app/core/network/api_constants.dart';
import 'package:mundra_bonded/utils/preference_utils.dart';

import 'main.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await PreferenceUtils.init();

  runApp(const MyApp());
  ApiConstants.appFlavor = Flavor.Chennai;
  runApp(MyApp());
}
