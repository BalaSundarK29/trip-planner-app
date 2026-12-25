

# TUI Mobility Hub – Trip Planner

A Flutter application that helps users find the cheapest travel route between cities, including multi-leg connections.

**GitHub:** https://github.com/BalaSundarK29/trip-planner-app

## Features

- Fetch cities and connections from REST APIs.
- Select departure and destination cities.
- Find the cheapest direct or multi-leg route.
- Display route details and total price.
- Visualize routes on an interactive map.
- Handle loading, error and empty states.

## Tech Stack

- Flutter & Dart
- BLoC – State Management
- Dio – REST API Integration
- Clean Architecture
- Equatable
- flutter_map – Map Visualization
- Mocktail & bloc_test – Testing

## Architecture

```text
lib/
 └── features/
     └── trip_planner/
         ├── data/
         │   ├── datasources/
         │   ├── models/
         │   └── repositories/
         ├── domain/
         │   ├── entities/
         │   ├── repositories/
         │   └── usecases/
         └── presentation/
             ├── bloc/
             ├── screens/
             └── widgets/
```

## API Configuration

The application uses the provided backend APIs:

- `GET /cities`
- `GET /connections`

Configure the API base URL:

```bash
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000/
```

Start the provided backend separately before running the application.

## Cheapest Route Algorithm

Implemented Dijkstra's algorithm using an adjacency list and priority queue.

- Finds the globally cheapest route.
- Supports multiple connections.
- Uses fewer legs when prices are equal.
- Handles unreachable destinations.

**Time Complexity:** O((V + E) log E)  
**Space Complexity:** O(V + E)

## Setup

```bash
flutter pub get
flutter run
```

## Testing

```bash
flutter analyze
flutter test
```

**Verification Results:**
- Flutter Analyze: No issues found.
- Flutter Test: 49 tests passed.

## Future Improvements

- Alternative route suggestions.
- Integration and end-to-end testing.
- Caching and offline support.
- Configurable map tile providers.

