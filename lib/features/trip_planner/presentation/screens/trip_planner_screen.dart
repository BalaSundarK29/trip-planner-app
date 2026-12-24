import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trip_planner/features/trip_planner/presentation/widgets/error_views.dart';
import 'package:trip_planner/features/trip_planner/presentation/widgets/intro_banner.dart';
import 'package:trip_planner/features/trip_planner/presentation/widgets/no_route_view.dart';
import 'package:trip_planner/features/trip_planner/presentation/widgets/section_title.dart';
import '../../../../core/constants/app_strings.dart';
import '../bloc/trip_planner_bloc.dart';
import '../bloc/trip_planner_event.dart';
import '../bloc/trip_planner_state.dart';
import '../widgets/city_autocomplete_field.dart';
import '../widgets/destination_carousel.dart';
import '../widgets/route_result/route_result_card.dart';

class TripPlannerScreen extends StatelessWidget {
  const TripPlannerScreen({super.key});

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<TripPlannerBloc>();

    // Listen before dispatching the event to avoid missing its result.
    final refreshCompleted = bloc.stream.firstWhere(
      (state) =>
          state.dataStatus == DataStatus.success ||
          state.dataStatus == DataStatus.failure,
    );

    bloc.add(const RefreshTripPlanner());

    await refreshCompleted;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.appBrand,
              style: TextStyle(fontSize: 11, letterSpacing: 1.4),
            ),
            Text(
              AppStrings.appTitle,
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: AppStrings.refreshData,
            onPressed: () =>
                context.read<TripPlannerBloc>().add(const RefreshTripPlanner()),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: BlocBuilder<TripPlannerBloc, TripPlannerState>(
        builder: (context, state) {
          if ((state.dataStatus == DataStatus.initial ||
                  state.dataStatus == DataStatus.loading) &&
              state.cities.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.dataStatus == DataStatus.failure && state.cities.isEmpty) {
            return ErrorView(
              message: state.errorMessage ?? AppStrings.unableToLoadTripData,
              onRetry: () => context.read<TripPlannerBloc>().add(
                const RefreshTripPlanner(),
              ),
            );
          }

          if (state.cities.isEmpty) {
            return EmptyView(
              onRetry: () => context.read<TripPlannerBloc>().add(
                const RefreshTripPlanner(),
              ),
            );
          }

          final cityNames = state.cities
              .map((city) => city.name)
              .toList(growable: false);

          return LayoutBuilder(
            builder: (context, constraints) {
              final horizontalPadding = constraints.maxWidth < 600
                  ? 16.0
                  : constraints.maxWidth < 1024
                  ? 24.0
                  : 32.0;

              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: RefreshIndicator(
                    onRefresh: () => _refresh(context),
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(
                        horizontalPadding,
                        18,
                        horizontalPadding,
                        32,
                      ),
                      children: [
                        const IntroBanner(),

                        const SizedBox(height: 22),

                        if (state.dataStatus == DataStatus.failure)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: InlineError(
                              message:
                                  state.errorMessage ??
                                  AppStrings.unableToLoadTripData,
                            ),
                          ),

                        const SectionTitle(
                          title: AppStrings.exploreDestinations,
                          subtitle: AppStrings.exploreDestinationsSubtitle,
                        ),

                        const SizedBox(height: 10),

                        DestinationCarousel(
                          cities: state.cities,
                          selectedCity: state.destinationCity,
                          onCitySelected: (city) {
                            context.read<TripPlannerBloc>().add(
                              DestinationCityChanged(city),
                            );
                          },
                        ),

                        const SizedBox(height: 24),

                        const SectionTitle(
                          title: AppStrings.planYourJourney,
                          subtitle: AppStrings.planYourJourneySubtitle,
                        ),

                        const SizedBox(height: 12),

                        CityAutocompleteField(
                          label: AppStrings.departureCity,
                          hint: AppStrings.departureCityHint,
                          cities: cityNames,
                          selectedCity: state.departureCity,
                          onSelected: (city) {
                            context.read<TripPlannerBloc>().add(
                              DepartureCityChanged(city),
                            );
                          },
                        ),

                        const SizedBox(height: 12),

                        CityAutocompleteField(
                          label: AppStrings.destinationCity,
                          hint: AppStrings.destinationCityHint,
                          cities: cityNames,
                          selectedCity: state.destinationCity,
                          onSelected: (city) {
                            context.read<TripPlannerBloc>().add(
                              DestinationCityChanged(city),
                            );
                          },
                        ),

                        const SizedBox(height: 14),

                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            onPressed: state.hasValidSelection
                                ? () => context.read<TripPlannerBloc>().add(
                                    const SearchRoute(),
                                  )
                                : null,
                            icon: const Icon(Icons.search),
                            label: const Text(AppStrings.findAvailableRoutes),
                          ),
                        ),

                        const SizedBox(height: 18),

                        if (state.routeStatus == RouteStatus.searching)
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: CircularProgressIndicator(),
                            ),
                          )
                        else if (state.routeStatus == RouteStatus.notFound)
                          const NoRouteView()
                        else if (state.routeStatus == RouteStatus.failure)
                          InlineError(
                            message:
                                state.errorMessage ??
                                AppStrings.couldNotSearchRoute,
                          )
                        else if (state.routeStatus == RouteStatus.found &&
                            state.routes.isNotEmpty)
                          RouteResultCard(routes: state.routes),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
