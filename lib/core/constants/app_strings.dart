/// Centralised application strings.
///
/// Keep user-facing labels, messages, errors and tooltips here.
class AppStrings {
  AppStrings._();

  // App
  static const String appName = 'TUI Mobility Hub';
  static const String appBrand = 'SONATA SOFTWARE';
  static const String appTitle = 'Trip Planner';

  // Common actions
  static const String refreshData = 'Refresh data';
  static const String retry = 'Retry';
  static const String refresh = 'Refresh';
  static const String clearField = 'Clear';
  static const String findAvailableRoutes = 'Find available routes';

  // Landing / planning screen
  static const String exploreDestinations = 'Explore destinations';
  static const String exploreDestinationsSubtitle =
      'Swipe and select a city to set your destination.';
  static const String planYourJourney = 'Plan your journey';
  static const String planYourJourneySubtitle =
      'Choose any two cities. We will find the lowest total fare.';
  static const String departureCity = 'Departure city';
  static const String departureCityHint = 'Where are you travelling from?';
  static const String destinationCity = 'Destination city';
  static const String destinationCityHint = 'Where would you like to go?';
  static const String heroTitle = 'The journey matters.';
  static const String heroSubtitle = 'Find the best-value way to get there.';

  // Route options and journey details
  static const String noRoutesAvailable = 'No routes available.';
  static const String cheapest = 'Cheapest';
  static const String sameDepartureDestination =
      'Same departure and destination';
  static const String journeyDetails = 'Journey details';
  static const String totalPrice = 'Total price';
  static const String alreadyAtDestination =
      'You are already at your destination.';
  static const String noFlightRequired = 'No flight is required.';
  static const String routeMap = 'Route map';
  static const String mapAttribution =
      'Map tiles © OpenStreetMap contributors. Route line uses coordinates supplied by the API.';

  // Empty, no-route and error states
  static const String noRouteFound = 'No route found';
  static const String noRouteDescription =
      'There is no available direct or connecting route between these cities in the current dataset.';
  static const String couldNotLoadTripData = 'Could not load trip data';
  static const String noTripDataAvailable = 'No trip data available';
  static const String emptyTripDataDescription =
      'The API returned no cities or connections. Try refreshing the data.';
  static const String unableToLoadTripData = 'Unable to load trip data.';
  static const String couldNotSearchRoute = 'Could not search this route.';
  static const String selectBothCities =
      'Please select both departure and destination cities.';

  // API / parsing errors
  static const String invalidCoordinates =
      'Coordinate must contain numeric lat and long.';
  static const String invalidConnectionCities =
      'Connection must contain non-empty from and to cities.';
  static const String invalidConnectionPrice =
      'Connection price must be a non-negative number.';
  static const String missingConnectionCoordinates =
      'Connection coordinates are missing.';
  static const String invalidConnectionCoordinates =
      'Connection endpoint coordinates are invalid.';
  static const String invalidCityFields =
      'City must contain name and imageUrl.';
  static const String missingRouteCities =
      'Departure and destination are required.';
  static const String invalidRoutePrices =
      'Route prices must be finite and non-negative.';
  static const String invalidConnectionsArray =
      "API response must contain a 'connections' array.";
  static const String invalidCitiesArray =
      "API response must contain a 'cities' array.";
  static const String invalidConnectionItem =
      'Connection item must be a JSON object.';
  static const String invalidCityItem = 'City item must be a JSON object.';

  // Network errors
  static const String networkTimeout =
      'The server took too long to respond. Please try again.';
  static const String connectionFailed =
      'Could not connect to the Trip Planner API. Check that the API is running and the base URL is correct.';
  static const String networkError =
      'A network error occurred. Please try again.';

  // Dynamic labels
  static String clearFieldTooltip(String label) => '$clearField $label';

  static String routesAvailable(int count) =>
      '$count ${count == 1 ? 'route' : 'routes'} available';

  static String routeNumber(int number) => 'Route $number';

  static String routePosition(int selected, int total) =>
      'Route $selected of $total';

  static String legCount(int count) => '$count ${count == 1 ? 'leg' : 'legs'}';

  static String flightLeg(int number) => 'Flight leg $number';

  static String routePriceHttpError(int statusCode) =>
      'The server returned HTTP $statusCode.';

  static String invalidResponse(String endpoint, String message) =>
      'Invalid $endpoint response: $message';
}
