import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:weather/views/screens/weather_page.dart';
import 'package:weather/controller/services/colors.dart';
import 'package:weather/controller/services/geolocator_location.dart';
import 'package:http/http.dart' as http;
import 'package:weather/views/reusables/snackbar.dart';

// The Provider file with all the required Business Logic
class MainProvider extends ChangeNotifier {
  final toast = MethodChannel("com_weather_toastCalling");

  final client = http.Client();
  bool? firstTimeSetupDone;
  bool isLoading = false;
  bool isDoneOnce = false;
  bool isRefreshingAll = false;
  bool cityAlreadyExist = false;
  bool isAddingCity = false;

  int indexHelper = 0;
  int humidity = 0;
  int pressure = 0;

  dynamic dataFromWebsite;
  dynamic reverseCodingResults;

  double latitude = 0.0;
  double longitude = 0.0;
  double temp = 0;
  double windSpeed = 0;

  String cityName = '';
  String countryName = '';
  String weatherDescription = '';
  String mainWeatherImage = 'images/sunny.png';
  String typeOfWeather = 'Clear';
  double feelsLike = 0;

  LinearGradient gradientBack = sunny;

  List<Map<String, dynamic>> dataList = [];
  // remember this order for dataList: latitude, longitude, cityName, apiData, tempList, weatherList

  void appStartingFunction() async {
    await gettingFirstTimeSetupDetails();
    await gettingDataFromStorage();
  }

  void puttingFirstTimeSetupToTrue() {
    firstTimeSetupDone = true;
    notifyListeners();
  }

  // writing down the sharedpreferences
  Future<void> settingFirstTimeData() async {
    final pref = await SharedPreferences.getInstance();
    firstTimeSetupDone = await pref.setBool('status', true);
    notifyListeners();
  }

  Future<void> gettingFirstTimeSetupDetails() async {
    final pref = await SharedPreferences.getInstance();
    firstTimeSetupDone = pref.getBool('status') ?? false;
    notifyListeners();
  }

  // The below function is for getting saved data from mobile storage
  Future<void> gettingDataFromStorage() async {
    final pref = await SharedPreferences.getInstance();
    final data = pref.getString('allData');
    if (data != null && data.isNotEmpty) {
      dataList = List<Map<String, dynamic>>.from(jsonDecode(data));
      dataFromWebsite = dataList[0]['apiData'];
      cityName = dataList[0]['cityName'];
      await settingUpMainData();
      await mainWeatherIconChanging();
    } else {
      if (kDebugMode) print('The Data List is empty right now');
    }
  }

  Future<void> helperFunction(BuildContext context) async {
    await gettingLocationCoords(context);
    if (kDebugMode) print('Now saving');
    await savingDataToMobile();
  }

  Future gettingLocationCoords(BuildContext context) async {
    isLoading = true;
    final b = ScaffoldMessenger.of(context);
    notifyListeners();
    try {
      dataFromWebsite = '';
      await locationSetup(context);
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(
          accuracy: .high,
          distanceFilter: 100,
        ),
      );
      latitude = position.latitude;
      longitude = position.longitude;
      if (kDebugMode) print('Latitude: $latitude and Longitude: $longitude');
      // now here below is the function for getting the reverse coding from the website
      String reverseCodingUrl =
          'http://api.openweathermap.org/geo/1.0/reverse?lat=$latitude&lon=$longitude&limit=5&appid=5e7ee8b6f949b363109fb9f4f4660b30';
      final reverseCoding = await http
          .get(Uri.parse(reverseCodingUrl))
          .timeout(Duration(seconds: 15));
      if (reverseCoding.statusCode == 200) {
        reverseCodingResults = json.decode(reverseCoding.body);
        if (kDebugMode) print(reverseCodingResults);
        cityName = reverseCodingResults[0]['name'];
      } else {
        if (kDebugMode) print('The Reverse Coding is not working');
      }
      await getWeatherData(latitude, longitude);
      if (dataList.isEmpty) {
        dataList.add({
          'latitude': reverseCodingResults[0]['lat'],
          'longitude': reverseCodingResults[0]['lon'],
          'cityName': reverseCodingResults[0]['name'],
          'apiData': dataFromWebsite,
          'tempList': temp,
          'weatherList': typeOfWeather,
        });
      } else {
        dataList[0] = {
          'latitude': reverseCodingResults[0]['lat'],
          'longitude': reverseCodingResults[0]['lon'],
          'cityName': reverseCodingResults[0]['name'],
          'apiData': dataFromWebsite,
          'tempList': temp,
          'weatherList': typeOfWeather,
        };
      }
      dataFromWebsite = '';
      reverseCodingResults = '';
      isLoading = false;
    } catch (e) {
      isLoading = false;
      if (kDebugMode) print('Network Error');
      if (context.mounted) {
        b.showSnackBar(globalBar('Network Error', context));
      }
    }
    isDoneOnce = true;
    notifyListeners();
  }

  Future<void> savingDataToMobile() async {
    final pref = await SharedPreferences.getInstance();
    final dataConverted = json.encode(dataList);
    await pref.setString('allData', dataConverted);
    if (kDebugMode) print('Data saved to mobile');
  }

  Future getWeatherData(double lati, double longi) async {
    String url =
        'https://api.openweathermap.org/data/3.0/onecall?lat=$lati&lon=$longi&appid=5e7ee8b6f949b363109fb9f4f4660b30';
    try {
      final result = await client
          .get(Uri.parse(url))
          .timeout(Duration(seconds: 20));
      if (result.statusCode == 200) {
        dataFromWebsite = json.decode(result.body);
        if (kDebugMode) print('$dataFromWebsite');
        await settingUpMainData();
        await mainWeatherIconChanging();
      } else {
        if (kDebugMode) print('Unable to receive the data');
      }
    } catch (e) {
      if (kDebugMode) print('Network Error');
    }
  }

  // Below is the function that is used for assigning the variables the data from the API
  Future settingUpMainData() async {
    temp = (dataFromWebsite['current']['temp'] - 273.15);
    feelsLike = (dataFromWebsite['current']['feels_like'] - 273.15);
    pressure = dataFromWebsite['current']['pressure'];
    typeOfWeather = dataFromWebsite['current']['weather'][0]['main'];
    weatherDescription =
        dataFromWebsite['current']['weather'][0]['description'];
    windSpeed = (dataFromWebsite['current']['wind_speed'] * 3.6);
    humidity = dataFromWebsite['current']['humidity'];
    notifyListeners();
  }

  // Below function is used for changing the Main Page Image based on weather API
  Future mainWeatherIconChanging() async {
    switch (typeOfWeather) {
      case 'Clear':
        mainWeatherImage = 'images/sun-high.png';
        gradientBack = sunny;

      case 'Clouds':
      case 'Haze':
      case 'Smoke':
        mainWeatherImage = 'images/cloud.png';
        gradientBack = cloudy;

      case 'Rain':
      case 'Drizzle':
      case 'Mist':
        mainWeatherImage = 'images/cloud-rain.png';
        gradientBack = rainy;

      case 'Thunderstorm':
      case 'Squall':
      case 'Tornado':
        mainWeatherImage = 'images/cloud-storm.png';
        gradientBack = stormy;

      case 'Snow':
        mainWeatherImage = 'images/snowflake.png';
        gradientBack = snowy;

      default:
        mainWeatherImage = 'images/sunny.png';
        gradientBack = sunny;
    }
  }

  // Below is the one function for chaning the image of the next 48 hours
  String forecastImageLoading(String weatherApi) {
    switch (weatherApi) {
      case 'Clear':
        return 'images/sun-high.png';

      case 'Clouds':
      case 'Haze':
      case 'Smoke':
        return 'images/cloud.png';

      case 'Rain':
      case 'Drizzle':
        return 'images/cloud-rain.png';

      case 'Thunderstorm':
      case 'Squall':
      case 'Tornado':
        return 'images/cloud-storm.png';

      case 'Snow':
        return 'images/snowflake.png';

      default:
        return 'images/sun-high.png';
    }
  }

  Future<void> refreshIndicatorFunction(int index) async {
    // now here making the working of the refresh to work when some user try to refresh the page
    dataFromWebsite = '';
    isLoading == true;
    String url =
        'https://api.openweathermap.org/data/3.0/onecall?lat=${dataList[index]['latitude']}&lon=${dataList[index]['longitude']}&appid=5e7ee8b6f949b363109fb9f4f4660b30';
    try {
      if (dataList.isNotEmpty) {
        final result = await client
            .get(Uri.parse(url))
            .timeout(Duration(seconds: 10));
        if (result.statusCode == 200) {
          dataFromWebsite = json.decode(result.body);
          if (kDebugMode) print('$dataFromWebsite');
          await settingUpMainData();
          await mainWeatherIconChanging();
          if (dataList.isEmpty) {
            if (kDebugMode) print('DataList is empty');
          } else {
            final tmZone = dataFromWebsite['timezone_offset'];
            final sunriseSetting = DateTime.fromMillisecondsSinceEpoch(
              (tmZone + dataFromWebsite['current']['sunrise']) * 1000,
              isUtc: true,
            );
            final sunsetSetting = DateTime.fromMillisecondsSinceEpoch(
              (tmZone + dataFromWebsite['current']['sunset']) * 1000,
              isUtc: true,
            );
            final sunriseConverted = DateFormat(
              'h:mm a',
            ).format(sunriseSetting);
            final sunsetConverted = DateFormat('h:mm a').format(sunsetSetting);
            dataList[index] = {
              ...dataList[index],
              'apiData': dataFromWebsite,
              'tempList': temp,
              'weatherList': typeOfWeather,
              'sunriseHour': sunriseConverted,
              'sunsetHour': sunsetConverted,
            };
          }
          await savingDataToMobile();
        } else {
          if (kDebugMode) print('Unable to receive the data');
        }
      } else {
        if (kDebugMode) print('DataList is empty so no updates');
      }
    } catch (e) {
      if (kDebugMode) print('Network Error');
    }
  }

  // making the helper for the changing of location and its data
  Future<void> changingLocation(int ind) async {
    if (ind == indexHelper) {
      if (kDebugMode) print('The Index is same, no changes');
      return;
    }
    await changingIndex(ind);
    await reChangingMainData(ind);
    notifyListeners();
  }

  // // making the function for  changing the index of data in the WeatherPage
  Future<void> changingIndex(int ind) async {
    indexHelper = ind;
  }

  // making the Function for changing the main elements of the page based on index
  Future<void> reChangingMainData(int ind) async {
    cityName = dataList[ind]['cityName'];
    temp = (dataList[ind]['apiData']['current']['temp'] - 273.15);
    feelsLike = (dataList[ind]['apiData']['current']['feels_like'] - 273.15);
    pressure = dataList[ind]['apiData']['current']['pressure'];
    typeOfWeather = dataList[ind]['apiData']['current']['weather'][0]['main'];
    weatherDescription =
        dataList[ind]['apiData']['current']['weather'][0]['description'];
    windSpeed = (dataList[ind]['apiData']['current']['wind_speed'] * 3.6);
    humidity = dataList[ind]['apiData']['current']['humidity'];
    await mainWeatherIconChanging();
  }

  Future<void> refreshAllFunction(BuildContext context) async {
    final b = ScaffoldMessenger.of(context);
    try {
      if (dataList.length > 1) {
        isRefreshingAll = true;
        notifyListeners();
        for (int i = 1; i < dataList.length; i++) {
          String url =
              'https://api.openweathermap.org/data/3.0/onecall?lat=${dataList[i]['latitude']}&lon=${dataList[i]['longitude']}&appid=5e7ee8b6f949b363109fb9f4f4660b30';
          final data = await http.get(Uri.parse(url));
          if (data.statusCode == 200) {
            final res = jsonDecode(data.body);
            if (kDebugMode) {
              print(res);
            }
            final tmZone = res['timezone_offset'];
            final sunriseSetting = DateTime.fromMillisecondsSinceEpoch(
              (tmZone + res['current']['sunrise']) * 1000,
              isUtc: true,
            );
            final sunsetSetting = DateTime.fromMillisecondsSinceEpoch(
              (tmZone + res['current']['sunset']) * 1000,
              isUtc: true,
            );
            final sunriseConverted = DateFormat(
              'h:mm a',
            ).format(sunriseSetting);
            final sunsetConverted = DateFormat('h:mm a').format(sunsetSetting);
            dataList[i] = {
              ...dataList[i],
              'apiData': (res),
              'tempList': (res['current']['temp'] - 273.15),
              'weatherList': (res['current']['weather'][0]['main']),
              'sunriseHour': sunriseConverted,
              'sunsetHour': sunsetConverted,
            };
          }
        }
        isRefreshingAll = false;
        if (context.mounted) {
          toast.invokeMethod('show_toast', {'text': 'All cities refreshed'});
          Navigator.of(context).pop();
        }
        await savingDataToMobile();
      } else {
        toast.invokeMethod('show_toast', {'text': 'Un-able to refresh'});
      }
    } catch (e) {
      toast.invokeMethod('show_toast', {'text': 'Un-able to refresh'});
      if (context.mounted) {
        Navigator.of(context).pop();
      }
      if (kDebugMode) print(e);
      isRefreshingAll = false;
    }
    notifyListeners();
  }

  // making the function for removing the location from the dataset
  void removingLocationDetails(int indexAt) async {
    dataList.removeAt(indexAt);
    await savingDataToMobile();
    notifyListeners();
  }

  // making the function for moving data one index previous if same index matches in Locations List
  void movingOneListBackThenDeletingTheLocation(int index) async {
    changingIndex(0);
    reChangingMainData(indexHelper);
    dataList.removeAt(index);
    await savingDataToMobile();
    notifyListeners();
  }

  String googlePlacesApi = "AIzaSyDQ2YO5rv0oYKkO9n-Xidu9PZroRB1-tuc";
  double lati = 0.0;
  double longi = 0.0;
  var uuid = const Uuid().v4();
  List data = [];
  TextEditingController? searchCont;
  bool isSearching = false;

  void controllerAssign() {
    if (kDebugMode) print(searchCont);
    searchCont = TextEditingController();
  }

  void disposing() {
    searchCont!.clear();
    // searchCont?.dispose();
  }

  void onChangingSearch() {
    if (searchCont!.text.trim().isEmpty) {
      data = [];
    }
    notifyListeners();
  }

  void onChange() {
    if (kDebugMode) print('The Function is being called');
    if (searchCont!.text.trim().isNotEmpty) {
      predictionFunction(searchCont!.text.trim());
    }
  }

  // making the function here for the working
  void predictionFunction(String input) async {
    String baseUrl = 'https://places.googleapis.com/v1/places:autocomplete';
    // now making the working of implementation
    try {
      isSearching = true;
      notifyListeners();
      final structure = await http.post(
        Uri.parse(baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'X-Goog-Api-Key': googlePlacesApi,
        },
        body: jsonEncode({'input': input, 'sessionToken': uuid}),
      );
      if (structure.statusCode == 200) {
        final response = json.decode(structure.body);
        data = response['suggestions'];
      } else {
        if (kDebugMode) {
          print('Unable to implement');
        }
      }
    } catch (e) {
      if (kDebugMode) print(e);
    }
    isSearching = false;
    notifyListeners();
  }

  Future<void> addingCityHelper(String plcId, BuildContext context) async {
    await gettingLocationData(plcId);
    await gettingDataOfSerachedPlace(context);
    isAddingCity = false;
    notifyListeners();
  }

  // making the function for the displaying of the data
  Future gettingLocationData(String placeId) async {
    try {
      isAddingCity = true;
      notifyListeners();
      lati = 0.0;
      longi = 0.0;
      String url = 'https://places.googleapis.com/v1/places/$placeId';
      final format = await client
          .get(
            Uri.parse(url),
            headers: {
              'Content-Type': 'application/json',
              'X-Goog-Api-Key': googlePlacesApi,
              'X-Goog-FieldMask': 'name,displayName,location',
            },
          )
          .timeout(Duration(seconds: 5));
      if (kDebugMode) print(format.statusCode);
      if (format.statusCode == 200) {
        final response = json.decode(format.body);
        // if (kDebugMode) print(response);
        lati = response['location']['latitude'];
        longi = response['location']['longitude'];
        if (kDebugMode) print('Latitude: $lati, Longitude: $longi');
      } else {
        if (kDebugMode) print('Unable to get it done');
      }
    } catch (e) {
      if (kDebugMode) print(e);
    }
  }

  Future<Map<String, dynamic>> reverseCodingCity() async {
    String api = '4decaf3c738147b0ba9bf812cffaac1b';
    String url =
        'https://api.geoapify.com/v1/geocode/reverse?lat=$lati&lon=$longi&apiKey=$api';

    // making the await request
    try {
      final request = await client.get(Uri.parse(url));
      if (request.statusCode == 200) {
        final response = json.decode(request.body);
        final city = response['features'][0]['properties']['city'];
        return {"city": city, "toMove": true};
      } else {
        if (kDebugMode) print('Not linked');
        return {"city": null, "toMove": false};
      }
    } catch (e) {
      return {"city": null, 'toMove': false};
    }
  }

  Future<void> gettingDataOfSerachedPlace(BuildContext context) async {
    dataFromWebsite = '';
    cityAlreadyExist = false;
    String url =
        'https://api.openweathermap.org/data/3.0/onecall?lat=$lati&lon=$longi&appid=5e7ee8b6f949b363109fb9f4f4660b30';
    try {
      // calling that Reverse Engineering function
      Map<String, dynamic> reverseData = await reverseCodingCity();
      if (kDebugMode) print('The second func called and data: $data');
      if (reverseData['toMove'] && reverseData['city'] != null) {
        for (int i = 0; i < dataList.length; i++) {
          if (reverseData['city'] == dataList[i]['cityName']) {
            cityAlreadyExist = true;
            if (kDebugMode) print('City Already Present');
            break;
          } else {
            if (kDebugMode) print('Moving Forward');
          }
        }
        if (dataList.isNotEmpty) {
          if (cityAlreadyExist == false) {
            final data = await client
                .get(Uri.parse(url))
                .timeout(Duration(seconds: 15));
            if (data.statusCode == 200) {
              dataFromWebsite = json.decode(data.body);
              dataList.add({
                'latitude': lati,
                'longitude': longi,
                'apiData': dataFromWebsite,
                'cityName': reverseData['city'],
                'tempList': (dataFromWebsite['current']['temp'] - 273.15),
                'weatherList': dataFromWebsite['current']['weather'][0]['main'],
              });
              dataFromWebsite = '';
              await savingDataToMobile();
              await changingIndex(dataList.length - 1);
              await reChangingMainData(indexHelper);
              if (!context.mounted) {
                return;
              }
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => const ModelClass()),
                (Route<dynamic> route) => false,
              );
              await toast.invokeMethod("show_toast", {
                'text': 'Added ${reverseData['city']}',
              });
            } else {
              if (kDebugMode) print('Un-able can\'t receive the data');
            }
          } else {
            if (!context.mounted) return;
            Navigator.of(context).pop();
            WidgetsBinding.instance.addPostFrameCallback((_) {
              FocusScope.of(context).unfocus();
            });
            toast.invokeMethod('show_toast', {'text': 'City already present'});
          }
        }
      } else {
        toast.invokeMethod('show_toast', {
          'text': 'Un-able to process due to location error',
        });
      }
    } catch (e) {
      if (kDebugMode) print(e);
      toast.invokeMethod('show_toast', {'text': e.toString()});
    }
    cityAlreadyExist = false;
  }
}
