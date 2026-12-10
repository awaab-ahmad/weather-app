import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:weather/views/screens/search_location.dart';
import 'package:weather/views/reusables/cards.dart';
import 'package:weather/controller/services/globals.dart';
import 'package:weather/controller/state/provider.dart';
import 'package:weather/views/styles/styles.dart';

// Making the Model Class and then shifting the data on basis

// ignore: must_be_immutable
class ModelClass extends StatefulWidget {
  const ModelClass({super.key});

  @override
  State<ModelClass> createState() => _ModelClassState();
}

class _ModelClassState extends State<ModelClass> {
  final GlobalKey<RefreshIndicatorState> refreshState =
      GlobalKey<RefreshIndicatorState>();
  DateTime dt = DateTime.now().toLocal();
  @override
  void initState() {
    super.initState();
    if (context.read<MainProvider>().isDoneOnce == false) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (kDebugMode) print(dt.hour);
        context.read<MainProvider>().helperFunction(context);
      });
    } else {
      if (kDebugMode) print('Its already done once');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const GradientContainer(),
          SafeArea(
            child: RefreshIndicator(
              backgroundColor: const Color(0xFFFFFFFF),
              color: const Color(0xFF0088FF),
              key: refreshState,
              onRefresh: () async {
                final p = context.read<MainProvider>();
                return p.refreshIndicatorFunction(p.indexHelper);
              },
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: .center,
                  children: [
                    const SizedBox(height: 5),
                    const TopRow(),
                    const _CityDetailsCard(),
                    const _HourlyDailyWholeContainer(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class TopRow extends StatelessWidget {
  const TopRow({super.key});

  @override
  Widget build(BuildContext context) {
    if (kDebugMode) print('The Top row rebuild');
    final sz = MediaQuery.sizeOf(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        mainAxisAlignment: .spaceBetween,
        children: [
          Container(
            padding: const .symmetric(horizontal: 10),
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0x1AFFFFFF),
              borderRadius: .circular(15),
              border: .all(color: const Color(0xFFFFFFFF), width: 1.5),
            ),
            child: IconButton(
              onPressed: () {
                bottomSheet(
                  context,
                  Padding(
                    padding: EdgeInsets.only(bottom: sz.height * 0.02),
                    child: const AllLocationsSheet(),
                  ),
                );
              },
              padding: EdgeInsets.zero,
              icon: Row(
                children: [
                  Icon(
                    Icons.location_on,
                    color: const Color(0xFFFFFFFF),
                    size: 25,
                  ),
                  Selector<MainProvider, String>(
                    selector: (_, pro) => pro.cityName,
                    builder: (_, city, _) {
                      return Text(city, style: Style.simpleWhite);
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 05),
          const _LoadingIndicator(),
          const Expanded(child: SizedBox()),
          Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(
              color: const Color(0x1AFFFFFF),
              borderRadius: .circular(10),
              border: .all(color: const Color(0xFFFFFFFF), width: 1.5),
            ),
            child: IconButton(
              onPressed: () {
                Navigator.of(context).push(navigator(SearchPage()));
              },
              padding: EdgeInsets.all(0),
              icon: Icon(Icons.add, color: const Color(0xFFFFFFFF), size: 35),
            ),
          ),
        ],
      ),
    );
  }
}

class GradientContainer extends StatelessWidget {
  const GradientContainer({super.key});

  @override
  Widget build(BuildContext context) {
    final sz = MediaQuery.sizeOf(context);
    return Selector<MainProvider, LinearGradient>(
      selector: (_, pro) => pro.gradientBack,
      builder: (context, gradientColor, child) => Container(
        width: sz.width * 1.0,
        height: sz.height * 1.0,
        decoration: BoxDecoration(gradient: gradientColor),
      ),
    );
  }
}

class _LoadingIndicator extends StatelessWidget {
  const _LoadingIndicator();

  @override
  Widget build(BuildContext context) {
    return Selector<MainProvider, bool>(
      selector: (_, pro) => pro.isLoading,
      builder: (_, loading, _) {
        if (loading) {
          return SizedBox(
            height: 30,
            width: 30,
            child: Card(
              color: const Color(0x00000000),
              shadowColor: const Color(0x00000000),
              child: CircularProgressIndicator(color: const Color(0xFFFFFFFF)),
            ),
          );
        }
        return SizedBox.shrink();
      },
    );
  }
}

class _CityDetailsCard extends StatelessWidget {
  const _CityDetailsCard({super.key});

  @override
  Widget build(BuildContext context) {
    if (kDebugMode) print('The Whole City card build');
    final sz = MediaQuery.sizeOf(context);
    return SizedBox(
      height: sz.height * 0.35,
      child: Card(
        margin: const EdgeInsets.all(0),
        color: const Color(0x00000000),
        shadowColor: const Color(0x00000000),
        child: Column(
          children: [
            const SizedBox(height: 5),
            Selector<MainProvider, String>(
              selector: (_, pro) => pro.mainWeatherImage,
              builder: (_, image, _) {
                return Image.asset(
                  image,
                  width: sz.width * 0.22,
                  color: const Color(0xFFFFFFFF),
                );
              },
            ),
            Row(
              mainAxisAlignment: .center,
              children: [
                Selector<MainProvider, double>(
                  selector: (_, pro) => pro.temp,
                  builder: (_, temp, _) =>
                      Text(temp.toStringAsFixed(0), style: Style.tempLarge),
                ),
                Transform.translate(
                  offset: Offset(0, -21),
                  child: const Text('°', style: Style.largeWhite),
                ),
              ],
            ),
            Row(
              mainAxisAlignment: .center,
              children: [
                Selector<MainProvider, String>(
                  selector: (_, pro) => pro.weatherDescription,
                  builder: (_, desc, _) => Text(desc, style: Style.simpleWhite),
                ),
                const SizedBox(width: 10),
              ],
            ),
            const SizedBox(height: 05),
            Row(
              mainAxisAlignment: .center,
              children: [
                Selector<MainProvider, double>(
                  selector: (_, pro) => pro.feelsLike,
                  builder: (context, feels, child) {
                    return Text(
                      'Feels like ${feels.toStringAsFixed(0)}°',
                      style: Style.dimWht1,
                    );
                  },
                ),
                Selector<MainProvider, int>(
                  selector: (_, pro) => pro.humidity,
                  builder: (_, humi, child) =>
                      Text(' ·  Humidity: $humi%', style: Style.dimWht1),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HourlyDailyWholeContainer extends StatelessWidget {
  const _HourlyDailyWholeContainer();

  @override
  Widget build(BuildContext context) {
    final sz = MediaQuery.sizeOf(context);
    return Container(
      height: sz.height * 0.57,
      width: double.maxFinite,
      decoration: BoxDecoration(
        color: const Color(0x33FFFFFF),
        border: .fromLTRB(top: BorderSide(color: const Color(0x4DFFFFFF))),
      ),
      child: Column(
        children: [
          const HourlyForecastCard(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Divider(
              thickness: 5,
              radius: .circular(20),
              color: const Color(0x33FFFFFF),
            ),
          ),
          const DailyForecastCard(),
        ],
      ),
    );
  }
}
