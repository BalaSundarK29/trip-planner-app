# TUI Mobility Hub – Trip Planner

A Flutter-based trip planning application that helps users explore destinations and find the cheapest available travel routes between cities.

The application retrieves city and connection data from a backend API, calculates cost-effective routes (including multi-leg journeys), and visualizes the selected journey on an interactive map.

## Features

- **Destination Discovery:** Browse available destinations through a swipeable destination carousel.
- **City Selection:** Select departure and destination cities using autocomplete fields.
- **Cheapest Route Calculation:** Find cost-effective routes using the available connections.
- **Multi-Leg Journeys:** Support journeys involving multiple intermediate cities.
- **Price Breakdown:** Display individual connection prices and the total journey cost.
- **Interactive Map:** Visualize journey legs and geographical coordinates.
- **No-Route Handling:** Display a meaningful message when no route is available.
- **API Integration:** Retrieve city and connection information dynamically.
- **Error Handling:** Handle loading, empty, and API failure states.
- **Refresh Support:** Reload trip data from the backend.

## Tech Stack

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform UI development |
| Dart | Application programming language |
| flutter_bloc | State management |
| Equatable | State and entity comparisons |
| Dio | REST API communication |
| flutter_map | Interactive map visualization |
| latlong2 | Geographic coordinates |
| flutter_svg | SVG asset rendering |
| Mocktail | Dependency mocking in tests |
| bloc_test | BLoC testing |
| Flutter Test | Unit and widget testing |

## Architecture

The project follows Clean Architecture principles with feature-based organization.

```text
lib/
├── app/
│   └── app_theme.dart
│
├── core/
│   └── constants/
│       └── app_strings.dart
│
└── features/
    └── trip_planner/
        ├── data/
        │   ├── datasources/
        │   ├── models/
        │   └── repositories/
        │
        ├── domain/
        │   ├── entities/
        │   ├── repositories/
        │   └── usecases/
        │
        └── presentation/
            ├── bloc/
            ├── screens/
            └── widgets/

test/
└── features/
    └── trip_planner/
        ├── domain/
        └── presentation/
```

### Architecture Layers

**1. Presentation Layer**
- Displays the trip planner interface.
- Uses Flutter BLoC to manage application state.
- Handles user interactions and route results.

**2. Domain Layer**
- Contains business entities and repository contracts.
- Implements trip-data retrieval and cheapest-route calculation use cases.
- Keeps business logic independent of Flutter UI and API implementation.

**3. Data Layer**
- Handles REST API communication.
- Parses API responses into application models.
- Implements repository contracts.

## Route Calculation

The application calculates available routes using connection data retrieved from the backend.

The route calculation considers:

- Departure and destination cities.
- Available connections between cities.
- Individual connection prices.
- Total cost of a journey.
- Multi-leg connections.

The objective is to identify the cheapest available journey and display its ordered travel legs and total price.

## Backend API Configuration

The application requires the challenge backend API to be running.

### Available endpoints

| Endpoint | Purpose |
|---|---|
| `/cities` | Retrieve available cities |
| `/connections` | Retrieve available travel connections |

### Start the backend

Navigate to the backend API directory:

```powershell
cd "C:\Users\balab\Downloads\TUI Challenge\TUI Challenge\api"
```

Activate your Python virtual environment if required, then run:

```powershell
python -m uvicorn main:app --reload --host 0.0.0.0 --port 8000
```

### Configure the API base URL

Use the appropriate URL for your execution environment:

| Environment | Base URL |
|---|---|
| Android Emulator | `http://10.0.2.2:8000` |
| Chrome / Web | `http://localhost:8000` |
| iOS Simulator | `http://localhost:8000` |
| Physical Android Device | `http://YOUR_COMPUTER_LAN_IP:8000` |

Replace the API base URL in the application's API configuration with the appropriate environment URL.

Make sure the backend is accessible before launching the application.

## Getting Started

### Prerequisites

- Flutter SDK
- Dart SDK
- Android Studio or Visual Studio Code
- Python backend environment
- Running challenge backend API

### 1. Clone the repository

```bash
git clone YOUR_GITHUB_REPOSITORY_URL
```

### 2. Navigate to the project

```bash
cd trip_planner
```

### 3. Install dependencies

```bash
flutter pub get
```

### 4. Start the backend API

Follow the Backend API Configuration instructions above.

### 5. Run the application

```bash
flutter run
```

To run on Chrome:

```bash
flutter run -d chrome
```

## Testing

The project includes automated tests to validate application behavior.

### Run all tests

```bash
flutter test
```

### Run a specific test file

```bash
flutter test test/features/trip_planner/presentation/screens/trip_planner_screen_test.dart
```

### Code formatting

```bash
dart format .
```

### Static analysis

```bash
flutter analyze
```

## Test Coverage Areas

The widget tests validate:

- Loading state.
- Empty data state.
- API failure state.
- Destination carousel.
- Departure and destination fields.
- Search button enabled and disabled states.
- Invalid city selection.
- No-route state.
- Route calculation error state.
- Successful route result.
- Searching indicator.
- Refresh button availability.

## Screenshots

Add application screenshots here before submission.

Suggested screenshots:

1. Destination discovery screen.
2. Departure and destination selection.
3. Cheapest route result.
4. Multi-leg route with price breakdown.
5. Interactive map visualization.
6. No-route state.

Example:

```markdown
![Home Screen](screenshots/home_screen.png)

![Route Result](screenshots/route_result.png)

![Route Map](screenshots/route_map.png)
```

## Future Improvements

- Add route filtering and sorting options.
- Improve offline handling and caching.
- Add more comprehensive integration tests.
- Improve accessibility and responsive layouts.
- Add support for additional travel preferences.

## Author

Developed as part of the TUI Mobility Hub Trip Planner coding challenge.

---

**Note:** This application requires the challenge backend API for retrieving city and connection data. Ensure the backend is running and the API base URL is configured correctly before starting the application.
