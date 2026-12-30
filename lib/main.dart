import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'cubits/sensor_cubit.dart';
import 'pages/dashboard_page.dart';
import 'services/hive_helper.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveHelper.instance.init();
  runApp(const HiveAiotApp());
}

class HiveAiotApp extends StatelessWidget {
  const HiveAiotApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SensorCubit()..init(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Peringatan Dini Bencana - Hive',
        theme: AppTheme.light(),
        home: const DashboardPage(),
      ),
    );
  }
}
