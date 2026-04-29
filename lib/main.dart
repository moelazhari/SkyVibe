import 'package:flutter/material.dart';
import 'dart:async';
import '/models/city_suggestion.dart';
import '/models/weather_data.dart';
import '/services/location_service.dart';
import '/services/weather_service.dart';
import '/services/geocoding_api_service.dart';
import '/views/currently_view.dart';
import '/views/today_view.dart';
import '/views/weekly_view.dart';
import 'constants/colors.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.accent,
          brightness: Brightness.dark,
        ),
      ),
      home: const WeatherPage(),
    );
  }
}

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage>
    with SingleTickerProviderStateMixin {

  final LocationService _locationService = LocationService();
  final GeocodingService _geocodingService = GeocodingService();
  final WeatherService _weatherService = WeatherService();

  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  Timer? _debounce;

  late TabController _tabController;

  WeatherData? _weatherData;
  String? _errorMessage;
  bool _isLoading = false;

  List<CitySuggestion> _suggestions = [];
  bool _showSuggestions = false;


  final List<Map<String, dynamic>> _tabs = [
    {'label': 'Currently', 'icon': Icons.access_time},
    {'label': 'Today', 'icon': Icons.calendar_today},
    {'label': 'Weekly', 'icon': Icons.calendar_month},
  ];

  Future<void> _getGeolocation() async { 
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _showSuggestions = false;
    });

    final location = await _locationService.getCurrentLocation();
    if (!location.isSuccess) {
      setState(() {
        _errorMessage = location.error;
        _isLoading = false;
      });
      return;
    }

    final city = await _geocodingService.reverseGeocode(
      location.latitude!,
      location.longitude!,
    );

    if (city == null){
      setState(() {
        _errorMessage = "Connection lost. Check your internet connection";
        _isLoading = false;
      });
    }

    await _fetchWeather(
      latitude: location.latitude!,
      longitude: location.longitude!,
      cityName: city?.name ??
          '${location.latitude!.toStringAsFixed(4)}, '
          '${location.longitude!.toStringAsFixed(4)}',
      region: city?.region ?? '',
      country: city?.country ?? '',
    );
  }
  
  Future<void> _onSearchChanged(String query) async {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    _debounce = Timer(const Duration(milliseconds: 300), () async {
    if (query.trim().length < 2) {
      setState(() {
        _suggestions = [];
        _showSuggestions = false;
      });
      return;
    }
      
    setState(() {
        _suggestions = [];
        _showSuggestions = false;
    });
    
  
    final results = await _geocodingService.searchCity(query);

    setState(() {
      if (results == null){
        _errorMessage = "Connection lost. Check your internet connection";
      }
      else{ 
        _suggestions = results;
        _showSuggestions = _suggestions.isNotEmpty;
      }
      });
  
    });}
  //User taps a suggestion
  void _onSuggestionSelected(CitySuggestion city) async {
    _searchController.text = city.name;
    setState(() {
      _showSuggestions = false;
      _suggestions = [];
    });

    await _fetchWeather(
      latitude: city.latitude,
      longitude: city.longitude,
      cityName: city.name,
      region: city.region,
      country: city.country,
    );
  }
  //User presses Enter without picking a suggestion
  void _onSearchSubmitted(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
        
    setState(() {
      _isLoading = true;
      _showSuggestions = false;
      _suggestions = [];
    });

    final results = await _geocodingService.searchCity(trimmed);

    if (results == null || results.isEmpty) {
      setState(() {
        _weatherData = null;
        _errorMessage = (results == null) ?  "Connection lost. Check your internet connection" : 'Could not find any result for the supplied address. or coordinates';
        _isLoading = false;
      });
      return ;
    }

    final city = results.first;
    await _fetchWeather(
      latitude: city.latitude,
      longitude: city.longitude,
      cityName: city.name,
      region: city.region,
      country: city.country,
    );

  }

  Future<void> _fetchWeather({
    required double latitude,
    required double longitude,
    required String cityName,
    required String region,
    required String country,
  }) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
 
    final weatherResult = await _weatherService.fetchWeather(
      latitude: latitude,
      longitude: longitude,
      cityName: cityName,
      region: region,
      country: country,
    );
 
    setState(() {
      _isLoading = false;
      if (weatherResult.isSuccess) {
        _weatherData = weatherResult.data;
        _errorMessage = null;
      } else {
        _errorMessage = weatherResult.error;
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this, initialIndex: 0);
    _getGeolocation();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
    decoration: const BoxDecoration(
      image: DecorationImage(
        image: AssetImage("assets/images/bg.jpg"),
        fit: BoxFit.cover,
      ),
    ),
    child:  Scaffold(
      backgroundColor: AppColors.background.withOpacity(0.8),
      appBar: AppBar(
        elevation: 0,
        toolbarHeight: 64,
        backgroundColor: AppColors.background.withOpacity(0.7),
        title: Container(
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.divider),
          ),
          child: Row(
            children: [
              const SizedBox(width: 12),
              const Icon(Icons.search_rounded, color: AppColors.textSecondary, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _searchController,
                  focusNode: _searchFocus,
                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 15),
                  decoration: const InputDecoration(
                    hintText: 'Search location...',
                    hintStyle: TextStyle(color: AppColors.textSecondary, fontSize: 15),
                    border: InputBorder.none,
                    isDense: true,
                  ),
                  onChanged: _onSearchChanged,
                  onSubmitted: _onSearchSubmitted,
                ),
              ),
              if (_searchController.text.isNotEmpty)
                GestureDetector(
                  onTap: () {
                    _searchController.clear();
                    setState(() { _suggestions = []; _showSuggestions = false; });
                  },
                  child: const Padding(
                    padding: EdgeInsets.all(8),
                    child: Icon(Icons.close_rounded, color: AppColors.textSecondary, size: 18),
                  ),
                ),
              const SizedBox(width: 4),
            ],
          ),
        ),
        actions: [
          GestureDetector(
            onTap: () { _searchController.clear(); _getGeolocation(); },
            child: Container(
              margin: const EdgeInsets.only(right: 16, top: 10, bottom: 10),
              width: 44,
              decoration: BoxDecoration(
                color: AppColors.accent.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.accent.withOpacity(0.4)),
              ),
              child: const Icon(Icons.near_me_rounded, color: AppColors.accent, size: 20),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.divider),
        ),
      ),
 
      body: Stack(children: [ 
          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(
                color: AppColors.accent,
                strokeWidth: 2,
              ))

          else if (_errorMessage != null)
              Container(
                width: double.infinity,
                color: AppColors.error.withOpacity(0.12),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: AppColors.error, size: 64),
                    const SizedBox(height: 8),
                    Text(
                        _errorMessage!,
                        style: const TextStyle(color: AppColors.error, fontSize: 24),
                        textAlign: TextAlign.center,
                      ),
                  ],
                ),
              )

          else if (_weatherData == null )
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.wb_cloudy_outlined,
                        size: 64, color: AppColors.textSecondary.withOpacity(0.4)),
                    const SizedBox(height: 16),
                    const Text('Search a location',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 18)),
                    const SizedBox(height: 4),
                    const Text('or tap the GPS button',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                  ],
                ),
              ),
            )
 
          else if (_weatherData != null)
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  CurrentlyView(data: _weatherData!),
                  TodayView(data: _weatherData!),
                  WeeklyView(data: _weatherData!),
                ],
              ),
            ),
 
          if (_showSuggestions && _suggestions.isNotEmpty)
            Container(
              decoration: const BoxDecoration(
                color: AppColors.surfaceLight,
                border: Border(bottom: BorderSide(color: AppColors.divider)),
              ),
              child: ListView.separated(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                itemCount: _suggestions.length > 5 ? 5 : _suggestions.length,
                separatorBuilder: (_, __) =>  const Divider(
                  height: 1,
                  color: AppColors.divider,
                  indent: 52,
                ),
                itemBuilder: (context, i) {
                  final s = _suggestions[i];
                  return ListTile(
                    dense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                    leading: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.accent.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.location_on_rounded, color: AppColors.accent, size: 16),
                    ),
                    // City name is large and bold — clearly the most visible
                    title: Text(
                      s.name,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    subtitle: Text(
                      '${s.region}, ${s.country}',
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                    ),
                    onTap: () => _onSuggestionSelected(s),
                  );
                },
              ),
            ), 
              
      ]),

      bottomNavigationBar: BottomAppBar(

        padding: EdgeInsets.zero,
        color:  Colors.transparent,
        child:    Container(
        decoration: BoxDecoration(
          color:  AppColors.surface.withOpacity(0.7),
          border: const Border(top: BorderSide(color: AppColors.divider)),
        ),
        child: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.accent,
          indicatorSize: TabBarIndicatorSize.label,
          indicatorWeight: 2,
          labelColor: AppColors.accent,
          unselectedLabelColor: AppColors.textSecondary,
          labelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          unselectedLabelStyle: const TextStyle(fontSize: 11),
          tabs: _tabs.map((tab) => Tab(
            text: tab['label'] as String,
            icon: Icon(tab['icon'] as IconData, size: 20),
            iconMargin: const EdgeInsets.only(bottom: 2),
          )).toList(),
        ),
      ),
    )
    ),
    );
  }
}