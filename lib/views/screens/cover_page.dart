// This is the file in which the very first screen would appear

import 'package:material_ui/material_ui.dart';
import 'package:weather/controller/services/geolocator_location.dart';
import 'package:weather/views/styles/styles.dart';

class CoverPage extends StatelessWidget {
  const CoverPage({super.key});

  @override
  Widget build(BuildContext context) {
    final sz = MediaQuery.sizeOf(context);
    return Scaffold(
      body: Container(
        height: sz.height * 1.0,
        width: double.maxFinite,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF1A3A6E),
              const Color(0xFF2A5FA8),
              const Color(0xFF4A8FD4),
            ],
          ),
        ),
        child: TweenAnimationBuilder(
          duration: Duration(seconds: 2),
          curve: Curves.easeOutCubic,
          tween: Tween(begin: Offset(0, 100), end: Offset.zero),
          builder: (_, offset, child) {
            return Transform.translate(
              offset: offset,
              child: Column(
                children: [
                  SizedBox(height: 80),
                  Image.asset(
                    'images/sun-high.png',
                    height: 90,
                    color: const Color(0xFFFFFFFF),
                  ),
                  const SizedBox(height: 30),
                  const Text('Clima', style: Style.large2),
                  const SizedBox(height: 20),
                  const Text(
                    textAlign: .center,
                    'Know before you go. \nAlways one step ahead of the sky.',
                    style: Style.dimWht1,
                  ),
                  const Expanded(child: SizedBox()),
                  ElevatedButton(
                    onPressed: () async {
                      await locationSetup(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0x00000000),
                      shadowColor: const Color(0x00000000),
                      fixedSize: Size(sz.width * 0.75, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: .circular(15),
                      ),
                      side: BorderSide(
                        color: const Color(0xB3FFFFFF),
                        width: 0.8,
                      ),
                    ),
                    child: Text('Get Started', style: Style.standardWhite),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
