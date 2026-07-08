import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../common/app_colors.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/components/glass_container.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../cubit/dashboard_cubit.dart';
import '../cubit/dashboard_state.dart';
import '../widgets/ad_ticker_widget.dart';
import '../widgets/image_slider_widget.dart';
import '../widgets/location_widget.dart';
import '../widgets/video_player_widget.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late DashboardCubit _dashboardCubit;

  @override
  void initState() {
    super.initState();
    _dashboardCubit = sl<DashboardCubit>();
    _dashboardCubit.loadDashboard();
  }

  @override
  Widget build(BuildContext buildContext) {
    return Scaffold(
      body: Stack(
        children: [
          // Base Cinematic Dark Background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.backgroundDark,
                  Color(0xFF0F172A),
                  Color(0xFF020617),
                ],
              ),
            ),
          ),

          // Outer padding for TV safe areas
          SafeArea(
            child: BlocProvider<DashboardCubit>.value(
              value: _dashboardCubit,
              child: BlocBuilder<DashboardCubit, DashboardState>(
                builder: (context, state) {
                  if (state is DashboardLoading) {
                    return const Center(
                      child: CircularProgressIndicator(color: AppColors.accent),
                    );
                  } else if (state is DashboardError) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: AppColors.error,
                            size: 64,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            "Error: ${state.message}",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton(
                            onPressed: () => _dashboardCubit.loadDashboard(),
                            child: const Text("Retry"),
                          ),
                        ],
                      ),
                    );
                  } else if (state is DashboardLoaded) {
                    final content = state.content;
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24.0,
                        vertical: 16.0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Top bar containing Brand/Logo on Left and Location + Logout on Right
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // Left Logo / Branding
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withValues(
                                        alpha: 0.2,
                                      ),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: AppColors.primary.withValues(
                                          alpha: 0.3,
                                        ),
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.connected_tv,
                                      color: AppColors.primaryLight,
                                      size: 24,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  const Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "SMART DASHBOARD",
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                          letterSpacing: 1.0,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),

                              // Right Actions: Live location, Refresh and Logout
                              Row(
                                children: [
                                  // Location Widget
                                  LocationWidget(
                                    locationText: state.locationText,
                                  ),
                                  const SizedBox(width: 12),

                                  // Refresh Button
                                  IconButton(
                                    onPressed: () =>
                                        _dashboardCubit.loadDashboard(),
                                    icon: const Icon(
                                      Icons.refresh,
                                      color: AppColors.textSecondaryDark,
                                    ),
                                    tooltip: "Refresh Data",
                                  ),

                                  // Logout Button
                                  IconButton(
                                    onPressed: () {
                                      context.read<AuthCubit>().logout();
                                      Navigator.of(
                                        context,
                                      ).pushReplacementNamed('/login');
                                    },
                                    icon: const Icon(
                                      Icons.logout_rounded,
                                      color: AppColors.error,
                                    ),
                                    tooltip: "Logout",
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Split Media Panel (Video Left, Image Slides Right)
                          Expanded(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Left Area: Video Player
                                Expanded(
                                  flex: 5,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Expanded(
                                        child: VideoPlayerWidget(
                                          videoId: content.videoId,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 20),

                                // Right Area: Image Slide/List Card
                                Expanded(
                                  flex: 3,
                                  child: GlassContainer(
                                    padding: const EdgeInsets.all(16.0),
                                    borderColor: AppColors.glassBorder,
                                    child: ImageSliderWidget(
                                      imageUrls: content.images,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Bottom Ticker Ad Widget
                          AdTickerWidget(ads: content.ads),
                        ],
                      ),
                    );
                  }

                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
