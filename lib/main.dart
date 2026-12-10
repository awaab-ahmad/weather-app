import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:weather/views/screens/cover_page.dart';
import 'package:weather/views/screens/weather_page.dart';
import 'package:weather/controller/state/provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) => MainProvider()..appStartingFunction(),
      child: const MainClass(),
    ),
  );
  // This is the main file that would used after the time swap
  WidgetsBinding.instance.addPostFrameCallback((_) {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: const Color.fromRGBO(0, 0, 0, 0),
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: const Color(0x00000000),
        systemNavigationBarIconBrightness: Brightness.dark,
        systemNavigationBarContrastEnforced: false,
      ),
    );
  });
}

class MainClass extends StatefulWidget {
  const MainClass({super.key});

  @override
  State<MainClass> createState() => _MainClassState();
}

class _MainClassState extends State<MainClass> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData.dark(),
      debugShowCheckedModeBanner: false,
      home: Selector<MainProvider, bool?>(
        selector: (_, pro) => pro.firstTimeSetupDone,
        builder: (_, setup, _) {
          if (setup == null) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (setup == false) {
            return const CoverPage();
          }
          return const ModelClass();
        },
      ),
    );
  }
}
