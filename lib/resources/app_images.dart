/// Central Image Resource definitions & Media Asset Arrays
class AppImages {
  AppImages._();

  // ─── Local Assets (defined in pubspec.yaml assets/images/) ───
  static const String evStationBanner = 'assets/images/ev_station_banner.png';
  static const String greenvoltStation = 'assets/images/greenvolt_station.jpg';
  static const String metroGridStation = 'assets/images/metro_grid_station.jpg';
  static const String urbanPulseStation = 'assets/images/urban_pulse_station.jpg';

  // ─── Network Photo Fallbacks & High-Resolution EV Imagery ───
  static const String modernSuperchargerHub =
      'https://images.unsplash.com/photo-1593941707882-a5bba14938c7?auto=format&fit=crop&w=1200&q=80';
  static const String teslaModelCharging =
      'https://images.unsplash.com/photo-1563720223185-11003d516935?auto=format&fit=crop&w=1200&q=80';
  static const String electricFleetDepot =
      'https://images.unsplash.com/photo-1617788138017-80ad40651399?auto=format&fit=crop&w=1200&q=80';
  static const String solarEvCanopy =
      'https://images.unsplash.com/photo-1558441719-8b489c652790?auto=format&fit=crop&w=1200&q=80';

  // ==========================================================================
  // IMAGE ARRAYS & LISTS
  // ==========================================================================

  /// Array list of local station hero images for sliders, banners & lists
  static const List<String> stationBanners = [
    evStationBanner,
    greenvoltStation,
    metroGridStation,
    urbanPulseStation,
  ];

  /// Array list of high-res EV charging imagery for galleries & carousels
  static const List<String> galleryImages = [
    modernSuperchargerHub,
    teslaModelCharging,
    electricFleetDepot,
    solarEvCanopy,
  ];

  /// Array list of EV Connector standards & descriptions
  static const List<Map<String, String>> connectorTypes = [
    {
      'name': 'CCS Combo 2',
      'standard': 'DC Fast Charging',
      'maxPower': '350 kW',
      'voltage': '800V DC',
      'compatibility': 'European & Indian Standard DC',
    },
    {
      'name': 'Type 2 (Mennekes)',
      'standard': 'AC Destination Charging',
      'maxPower': '22 kW',
      'voltage': '400V 3-Phase AC',
      'compatibility': 'Universal European & Indian AC',
    },
    {
      'name': 'CHAdeMO',
      'standard': 'DC Fast Charging',
      'maxPower': '62.5 kW',
      'voltage': '500V DC',
      'compatibility': 'Nissan Leaf & Japanese EVs',
    },
    {
      'name': 'GB/T Standard',
      'standard': 'DC Rapid Charging',
      'maxPower': '120 kW',
      'voltage': '750V DC',
      'compatibility': 'Heavy Commercial & Bus Fleets',
    },
  ];

  /// Array list of EV Vehicle brand models supported on the platform
  static const List<String> supportedEvBrands = [
    'Tesla Model 3 / Y / S',
    'Tata Nexon EV Max',
    'Hyundai Ioniq 5 / Kona EV',
    'MG ZS EV Excite',
    'Kia EV6 GT-Line',
    'Mahindra XUV400 EV',
    'BYD Atto 3 / Seal',
    'BMW iX xDrive40',
    'Mercedes-Benz EQB',
    'Audi e-tron 55',
  ];

  /// Array list of Payment Provider Methods
  static const List<Map<String, String>> paymentMethods = [
    {'title': 'Apple Pay', 'type': 'NFC / Wallet', 'code': 'apple_pay'},
    {'title': 'Google Pay', 'type': 'UPI / Wallet', 'code': 'google_pay'},
    {'title': 'Credit / Debit Card', 'type': 'Visa / Mastercard', 'code': 'card'},
    {'title': 'VoltWallet Credits', 'type': 'In-App Balance', 'code': 'wallet'},
    {'title': 'UPI Direct QR', 'type': 'Instant Bank Pay', 'code': 'upi'},
  ];

  /// Array list of Onboarding Feature Titles
  static const List<String> onboardingFeatures = [
    'Find High-Speed EV Chargers Nearby',
    'Reserve Charging Slots Ahead of Time',
    'Live Telemetry & Plug-and-Charge Automation',
    'Seamless Wallet Payments & Receipts',
  ];

  /// Get image from banner array safely by index
  static String getBannerByIndex(int index) {
    if (stationBanners.isEmpty) return evStationBanner;
    return stationBanners[index % stationBanners.length];
  }
}
