import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:weather/controller/services/globals.dart';
import 'package:weather/controller/services/colors.dart';
import 'package:weather/controller/state/provider.dart';
import 'package:weather/views/reusables/snackbar.dart';
import 'package:weather/views/styles/styles.dart';

class HourlyForecastCard extends StatelessWidget {
  const HourlyForecastCard({super.key});

  @override
  Widget build(BuildContext context) {
    final sz = MediaQuery.sizeOf(context);
    return Consumer<MainProvider>(
      builder: (context, p, child) => Column(
        crossAxisAlignment: .start,
        children: [
          p.dataList.isEmpty
              ? Center(
                  child: const Text(
                    'Loading First time setup',
                    style: Style.smlStandardWhite,
                  ),
                )
              : SizedBox(
                  height: sz.height * 0.15,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount:
                        (p.dataList[p.indexHelper]['apiData']['hourly'] as List)
                            .length,
                    itemBuilder: (context, index) {
                      final dataStream =
                          p.dataList[p.indexHelper]['apiData']['hourly'][index];
                      final dt = dataStream['dt'];
                      final time = DateTime.fromMillisecondsSinceEpoch(
                        dt * 1000,
                        isUtc: true,
                      ).toLocal();
                      final formattedTime = DateFormat('h a').format(time);
                      double temp = (dataStream['temp'] - 273.15);
                      String image = p.forecastImageLoading(
                        dataStream['weather'][0]['main'],
                      );
                      return _PerHourCard(
                        formattedTime: formattedTime,
                        image: image,
                        temp: temp,
                      );
                    },
                  ),
                ),
        ],
      ),
    );
  }
}

class _PerHourCard extends StatelessWidget {
  final String formattedTime;
  final String image;
  final double temp;
  const _PerHourCard({
    required this.formattedTime,
    required this.image,
    required this.temp,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: .antiAlias,
      color: const Color(0x00666666),
      shape: cardRadius,
      elevation: 0,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 15, vertical: 08),
        child: Column(
          children: [
            Text(formattedTime, style: Style.smlStandardWhite),
            const Expanded(child: SizedBox()),
            Image.asset(image, height: 23, color: const Color(0xFFFFFFFF)),
            const Expanded(child: SizedBox()),
            Row(
              mainAxisAlignment: .center,
              children: [
                Text(temp.toStringAsFixed(0), style: Style.standardWhite),
                Transform.translate(
                  offset: Offset(0, -8),
                  child: const Text('°', style: Style.standardWhite),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class DailyForecastCard extends StatelessWidget {
  const DailyForecastCard({super.key});

  @override
  Widget build(BuildContext context) {
    final sz = MediaQuery.sizeOf(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 05),
      child: Consumer<MainProvider>(
        builder: (context, p, child) => p.dataList.isEmpty
            ? Center(
                child: const Text(
                  'Loading First Time setup',
                  style: Style.smlStandardWhite,
                ),
              )
            : SizedBox(
                height: sz.height * 0.35,
                child: Card(
                  margin: .zero,
                  clipBehavior: .antiAlias,
                  color: Colors.transparent,
                  shadowColor: Colors.transparent,
                  child: ListView.builder(
                    itemCount:
                        p.dataList[p.indexHelper]['apiData']['daily'].length,
                    itemBuilder: (context, index) {
                      final dataStream =
                          p.dataList[p.indexHelper]['apiData']['daily'][index];
                      final weatherApi = dataStream['weather'][0]['main'];
                      // making the weekend days for here work
                      final time = DateTime.fromMillisecondsSinceEpoch(
                        dataStream['dt'] * 1000,
                        isUtc: true,
                      ).toLocal();
                      String formattedDay = DateFormat('EE').format(time);
                      String fullday = DateFormat('EEEE, MMM dd').format(time);
                      final image = p.forecastImageLoading(weatherApi);
                      double tempMin = (dataStream['temp']['min'] - 273.15);
                      double tempMax = (dataStream['temp']['max'] - 273.15);
                      String desc = dataStream['weather'][0]['description'];
                      final humidity = dataStream['humidity'];
                      final pressure = dataStream['pressure'];
                      double dayTemp =
                          (dataStream['feels_like']['day'] - 273.15);
                      double nightTemp =
                          (dataStream['feels_like']['night'] - 273.15);
                      double winds = (dataStream['wind_speed'] * 3.6);
                      final summary = dataStream['summary'];
                      return Material(
                        color: const Color(0x00000000),
                        child: Padding(
                          padding: const .symmetric(vertical: 3),
                          child: ExpansionTile(
                            shape: RoundedRectangleBorder(
                              borderRadius: .circular(20),
                            ),
                            onExpansionChanged: (value) {
                              if (kDebugMode) print(fullday);
                            },
                            expandedCrossAxisAlignment: .start,
                            collapsedIconColor: const Color(0xFFFFFFFF),
                            iconColor: const Color(0xFFFFFFFF),
                            backgroundColor: const Color(0x4D000000),
                            tilePadding: .symmetric(
                              horizontal: 15,
                              vertical: 0,
                            ),
                            visualDensity: const VisualDensity(vertical: -4),
                            title: _ExpansionTitle(
                              day: formattedDay,
                              image: image,
                              tempMin: tempMin,
                              tempMax: tempMax,
                            ),
                            children: [
                              _ExpansionTilePerDay(
                                img: image,
                                fullday: fullday,
                                desc: desc,
                                tempMin: tempMin,
                                tempMax: tempMax,
                                humidity: humidity,
                                winds: winds,
                                pressure: pressure,
                                dayTemp: dayTemp,
                                nightTemp: nightTemp,
                                summary: summary,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
      ),
    );
  }
}

class _ExpansionTitle extends StatelessWidget {
  final String day, image;
  final double tempMin, tempMax;
  const _ExpansionTitle({
    required this.day,
    required this.image,
    required this.tempMin,
    required this.tempMax,
  });

  @override
  Widget build(BuildContext context) {
    final sz = MediaQuery.sizeOf(context);
    return Row(
      children: [
        SizedBox(
          width: sz.width * 0.24,
          child: Text(day, style: Style.simpleWhite),
        ),
        Image.asset(image, height: 30, color: const Color(0xFFFFFFFF)),
        const Expanded(child: SizedBox()),
        SizedBox(
          width: sz.width * 0.35,
          child: Row(
            mainAxisAlignment: .end,
            children: [
              Text('${tempMin.toStringAsFixed(0)}°', style: Style.simpleWhite),
              Text(' ${tempMax.toStringAsFixed(0)}°', style: Style.simpleWhite),
              const SizedBox(width: 5),
            ],
          ),
        ),
      ],
    );
  }
}

class _ExpansionTilePerDay extends StatelessWidget {
  final String fullday, img, desc, summary;
  final double tempMin, tempMax, winds, dayTemp, nightTemp;
  final dynamic humidity, pressure;
  const _ExpansionTilePerDay({
    required this.img,
    required this.fullday,
    required this.desc,
    required this.tempMin,
    required this.tempMax,
    required this.humidity,
    required this.winds,
    required this.pressure,
    required this.dayTemp,
    required this.nightTemp,
    required this.summary,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .start,
      children: [
        Padding(
          padding: const .symmetric(horizontal: 10),
          child: Row(
            children: [
              Image.asset(img, height: 50, color: const Color(0xFFFFFFFF)),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: .start,
                children: [
                  Text(fullday, style: Style.dimWht1),
                  Text(desc, style: Style.simpleWhite),
                  Text(
                    'Low ${tempMin.toStringAsFixed(0)}° · High ${tempMax.toStringAsFixed(0)}°',
                    style: Style.dimWht1,
                  ),
                ],
              ),
            ],
          ),
        ),
        Divider(color: const Color(0x33FFFFFF)),
        Padding(
          padding: const .symmetric(horizontal: 10),
          child: Row(
            children: [
              _HumiWindPre(
                img: 'images/droplet.png',
                title: 'Humidity',
                value: humidity,
                valueType: '%',
              ),
              const Expanded(child: SizedBox()),
              Container(height: 60, width: 1, color: const Color(0x33FFFFFF)),
              const Expanded(child: SizedBox()),
              _HumiWindPre(
                img: 'images/wind.png',
                title: 'Wind',
                value: winds.toStringAsFixed(0),
                valueType: 'km/h',
              ),
              const Expanded(child: SizedBox()),
              Container(height: 60, width: 1, color: const Color(0x33FFFFFF)),
              const Expanded(child: SizedBox()),
              _HumiWindPre(
                img: 'images/brand-speedtest.png',
                title: 'Pressure',
                value: pressure,
                valueType: 'hPa',
              ),
            ],
          ),
        ),
        Divider(color: const Color(0x33FFFFFF)),
        Padding(
          padding: const .symmetric(horizontal: 10),
          child: Row(
            children: [
              _DayNightTemp(time: 'Day', temp: dayTemp),
              const Expanded(child: SizedBox()),
              Container(height: 80, width: 1, color: const Color(0x33FFFFFF)),
              const Expanded(child: SizedBox()),
              _DayNightTemp(time: 'Night', temp: nightTemp),
            ],
          ),
        ),
        Divider(color: const Color(0x33FFFFFF)),
        Padding(
          padding: const .symmetric(horizontal: 10),
          child: Text(summary, style: Style.smlStandardWhite),
        ),
        const SizedBox(height: 10),
      ],
    );
  }
}

class _HumiWindPre extends StatelessWidget {
  final String img, title, valueType;
  final dynamic value;
  const _HumiWindPre({
    required this.img,
    required this.title,
    required this.value,
    required this.valueType,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Image.asset(img, height: 20, color: const Color(0xFFFFFFFF)),
        const SizedBox(height: 5),
        Text(title, style: Style.dimWhite2),
        const SizedBox(height: 5),
        Text('$value $valueType', style: Style.simpleWhite),
      ],
    );
  }
}

class _DayNightTemp extends StatelessWidget {
  final String time;
  final double temp;
  const _DayNightTemp({required this.time, required this.temp});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('Feels like · $time', style: Style.dimWht1),
        Text('${temp.toStringAsFixed(0)}°', style: Style.medWhite),
      ],
    );
  }
}

class AllLocationsSheet extends StatelessWidget {
  const AllLocationsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    if (kDebugMode) print('Location Sheet rebuilt');
    final sz = MediaQuery.sizeOf(context);
    return Container(
      clipBehavior: .antiAlias,
      margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
      height: sz.height * 0.47,
      width: sz.width * 0.9,
      decoration: BoxDecoration(
        color: const Color(0x33FFFFFF),
        border: BoxBorder.all(
          width: 1.5,
          color: const Color.fromARGB(106, 255, 255, 255),
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: .start,
        children: [
          const SizedBox(height: 05),
          Center(
            child: const SizedBox(
              height: 15,
              width: 70,
              child: Card(color: Color(0xFFffffff)),
            ),
          ),
          const SizedBox(height: 05),
          Row(
            mainAxisAlignment: .spaceBetween,
            children: [
              const Text('Added Locations', style: Style.simpleWhite),
              context.watch<MainProvider>().isRefreshingAll == true
                  ? SizedBox(
                      height: 30,
                      width: 30,
                      child: Card(
                        color: const Color(0x00000000),
                        shadowColor: const Color(0x00000000),
                        child: CircularProgressIndicator(
                          color: const Color(0xFFFFFFFF),
                        ),
                      ),
                    )
                  : ElevatedButton(
                      onPressed: () async {
                        await context.read<MainProvider>().refreshAllFunction(
                          context,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 0,
                        ),
                        visualDensity: VisualDensity(vertical: -2),
                      ),
                      child: const Text(
                        'Refresh All',
                        style: Style.standardWhite,
                      ),
                    ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Card(
              margin: const EdgeInsets.all(0),
              clipBehavior: .antiAlias,
              color: const Color(0x00000000),
              shadowColor: const Color(0x00000000),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: ListView.builder(
                itemCount: context.read<MainProvider>().dataList.length,
                itemBuilder: (context, index) {
                  final p = context.read<MainProvider>();
                  LinearGradient color = sunny;
                  // making the switch here for the working
                  color = colorReturner(
                    index,
                    context.read<MainProvider>().dataList[index]['weatherList'],
                  );
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 04),
                    child: GestureDetector(
                      onTap: () {
                        p.changingLocation(index);
                        if (!context.mounted) return;
                        Navigator.of(context).pop();
                        final text = 'Data of ${p.dataList[index]['cityName']}';
                        p.toast.invokeMethod('show_toast', {'text': text});
                      },
                      child: Container(
                        padding: const EdgeInsets.only(
                          left: 15,
                          top: 10,
                          bottom: 10,
                          right: 5,
                        ),
                        height: sz.height * 0.1,
                        width: sz.width * 0.85,
                        decoration: BoxDecoration(
                          gradient: color,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: sz.width * 0.52,
                              child: Column(
                                crossAxisAlignment: .start,
                                children: [
                                  Text(
                                    p.dataList[index]['cityName'],
                                    style: Style.simpleWhite,
                                  ),
                                  const Expanded(child: SizedBox()),
                                  Text(
                                    p.dataList[index]['weatherList'],
                                    style: Style.simpleWhite,
                                  ),
                                ],
                              ),
                            ),
                            const Expanded(child: SizedBox()),
                            Text(
                              p.dataList[index]['tempList'].toStringAsFixed(0),
                              style: Style.medWhite,
                            ),
                            Transform.translate(
                              offset: Offset(0, -10),
                              child: const Text('°', style: Style.simpleWhite),
                            ),
                            IconButton(
                              onPressed: () {
                                final p = context.read<MainProvider>();
                                if (index == 0) {
                                } else {
                                  p.movingOneListBackThenDeletingTheLocation(
                                    index,
                                  );
                                  if (!context.mounted) return;
                                  Navigator.pop(context);
                                }
                              },
                              color: const Color(0xFF000000),
                              padding: const EdgeInsets.all(0),
                              icon: index == 0
                                  ? Icon(
                                      Icons.location_on,
                                      size: 30,
                                      color: const Color(0xFFFFFFFF),
                                    )
                                  : Image.asset(
                                      'images/trash.png',
                                      height: 30,
                                      color: const Color(0xFFFFFFFF),
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 05),
        ],
      ),
    );
  }
}

LinearGradient colorReturner(int index, String address) {
  switch (address) {
    case 'Clear':
      return sunny;

    case 'Clouds':
    case 'Haze':
    case 'Smoke':
      return cloudy;

    case 'Rain':
    case 'Drizzle':
    case 'Mist':
      return rainy;

    case 'Thunderstorm':
    case 'Squall':
    case 'Tornado':
      return stormy;

    case 'Snow':
      return snowy;

    default:
      return sunny;
  }
}
