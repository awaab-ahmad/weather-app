import 'package:material_ui/material_ui.dart';

/*
Here would be the list of all the colors that are going to be used
*/
final begin = Alignment.topCenter;
final end = Alignment.bottomCenter;

LinearGradient sunny = LinearGradient(
  begin: begin,
  end: end,
  colors: [
    const Color(0xFFFFAA33),
    const Color(0xFFFF9B1A),
    const Color(0xFFFF6A00),
    const Color(0xFFE85D00),
  ],
);

LinearGradient cloudy = LinearGradient(
  begin: begin,
  end: end,
  colors: [Color(0xFF8E9EB5), Color(0xFF6B7D94), const Color(0xFF6B7D94)],
);

LinearGradient rainy = LinearGradient(
  begin: begin,
  end: end,
  colors: [
    const Color(0xFF4A6FA5),
    const Color(0xFF2D4E7E),
    const Color(0xFF1A3057),
  ],
);

LinearGradient stormy = LinearGradient(
  begin: begin,
  end: end,
  colors: [
    const Color(0xFF3A3550),
    const Color(0xFF252038),
    const Color(0xFF12100E),
  ],
);

LinearGradient snowy = LinearGradient(
  begin: begin,
  end: end,
  colors: [Color(0xFF4FA2FF), Color(0xFFE5F4FF)],
);

// Making the color of the Card that would be used throughout the application with opacity
Color cardColor = const Color(0x33727272);
Color buttonColor = const Color(0xFF5C64FF);
