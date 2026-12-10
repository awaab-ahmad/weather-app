import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:weather/controller/state/provider.dart';
import 'package:weather/views/styles/styles.dart';

class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF4FA2FF),
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 08),
          child: Column(
            crossAxisAlignment: .start,
            children: [
              const SizedBox(height: 05),
              const _TopBar(),
              const SizedBox(height: 20),
              const Text('Search Locations to Add', style: Style.standardWhite),
              const SizedBox(height: 10),
              const _LocationField(),
              const SizedBox(height: 10),
              const _LocationsSearched(),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: .start,
      children: [
        GestureDetector(
          onTap: () {
            FocusManager.instance.primaryFocus!.unfocus();
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Navigator.of(context).pop();
            });
          },
          child: Icon(
            Icons.arrow_back,
            size: 30,
            color: const Color(0xffffffff),
          ),
        ),
        const Expanded(flex: 2, child: SizedBox()),
        const Text('Add Location', style: Style.simpleWhite),
        const Expanded(flex: 2, child: SizedBox()),
        Selector<MainProvider, bool>(
          selector: (_, pro) => pro.isAddingCity,
          builder: (_, isAdding, _) {
            if (isAdding) {
              return SizedBox(
                height: 25,
                width: 25,
                child: CircularProgressIndicator(
                  color: const Color(0xFFFFFFFF),
                ),
              );
            }
            return const Expanded(child: SizedBox.shrink());
          },
        ),
      ],
    );
  }
}

class _LocationField extends StatefulWidget {
  const _LocationField();

  static final focus = OutlineInputBorder(
    borderSide: BorderSide(color: const Color(0xFFFFFFFF), width: 1.5),
    borderRadius: BorderRadius.circular(25),
  );

  static final enabled = OutlineInputBorder(
    borderSide: BorderSide(width: 1.5, color: const Color(0xFFFFFFFF)),
    borderRadius: BorderRadius.circular(20),
  );

  @override
  State<_LocationField> createState() => _LocationFieldState();
}

class _LocationFieldState extends State<_LocationField> {
  @override
  void initState() {
    super.initState();
    final p = context.read<MainProvider>();
    p.controllerAssign();
    p.searchCont!.addListener(() {
      p.onChange();
    });
  }

  @override
  void didChangeDependencies() {
    context.read<MainProvider>().disposing();
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
      controller: context.read<MainProvider>().searchCont,
      onChanged: (value) {
        context.read<MainProvider>().onChangingSearch();
      },
      cursorColor: const Color(0xFFFFFFFF),
      style: Style.standardWhite,
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(horizontal: 08, vertical: 0),
        focusedBorder: _LocationField.focus,
        enabledBorder: _LocationField.enabled,
        prefixIcon: Icon(
          Icons.location_city,
          color: const Color(0xFFFFFFFF),
          size: 30,
        ),
        hintText: 'Search Place',
        hintStyle: Style.standardWhite,
      ),
    );
  }
}

class _LocationsSearched extends StatelessWidget {
  const _LocationsSearched();

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        shadowColor: const Color(0x00000000),
        clipBehavior: .antiAlias,
        color: const Color(0x00FFFFFF),
        child: Selector<MainProvider, bool>(
          selector: (_, pro) => pro.isSearching,
          builder: (_, searching, _) {
            if (searching) {
              return Center(
                child: CircularProgressIndicator(
                  color: const Color(0xFFFFFFFF),
                ),
              );
            }
            return Selector<MainProvider, dynamic>(
              selector: (_, pro) => pro.data,
              builder: (_, data, _) => ListView.builder(
                itemCount: data.length,
                itemBuilder: (cntx, index) {
                  // now making the things to go working perfectly
                  final ind = data[index]['placePrediction'];
                  final placeName = ind['text']['text'];
                  final placeId = ind['placeId'];
                  return Padding(
                    padding: const .symmetric(vertical: 2),
                    child: ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: .circular(20),
                      ),
                      contentPadding: const .symmetric(
                        vertical: 1,
                        horizontal: 5,
                      ),
                      tileColor: const Color.fromARGB(88, 114, 114, 114),
                      onTap: () async {
                        if (kDebugMode) print(placeId);
                        final p = context.read<MainProvider>();
                        await p.addingCityHelper(placeId, context);
                      },
                      leading: Icon(
                        Icons.location_on,
                        color: const Color(0xFFFFFFFF),
                        size: 30,
                      ),
                      title: Text(placeName, style: Style.standardWhite),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
