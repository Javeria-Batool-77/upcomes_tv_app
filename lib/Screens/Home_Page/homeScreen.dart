// lib/Screens/Home_Page/homeScreen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:upcomes_tv_app/blocs/home_bloc/home_bloc.dart';
import 'package:upcomes_tv_app/blocs/home_bloc/home_event.dart' as home_events;
import 'package:upcomes_tv_app/blocs/home_bloc/home_state.dart';
import 'package:upcomes_tv_app/models/content_models/basic_content_model.dart';
import 'package:upcomes_tv_app/widgets/home_screen_widgets/content_list_section.dart';
import 'package:upcomes_tv_app/widgets/home_screen_widgets/featured_banner.dart';
import '../Search_Filter/movie_detail_screen.dart';
import '../Search_Filter/series_detail_screen.dart';
import '../Search_Filter/live_channel_detail_screen.dart';
import 'package:upcomes_tv_app/Screens/Home_Page/viewAllScreen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => const HomeView();
}

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  @override
  void initState() {
    super.initState();
    // Trigger home page data load
    context.read<HomeBloc>().add(home_events.LoadHomePage());
  }

  List<BasicContent> _getVerticalContentList(HomeState state) {
    switch (state.selectedFilter) {
      case ContentFilter.movies:
        return state.movies;
      case ContentFilter.series:
        return state.series;
      case ContentFilter.liveChannels:
        return state.liveChannels;
      case ContentFilter.all:
        return [];
    }
  }

  void _handleContentTap(BuildContext context, BasicContent content) {
    switch (content.type.toLowerCase()) {
      case 'movie':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => MovieDetailScreen(
              id: content.id,
              type: content.type,
            ),
          ),
        );
        break;
      case 'series':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SeriesDetailScreen(
              id: content.id,
              type: content.type,
            ),
          ),
        );
        break;
      case 'live_channel':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => LiveChannelDetailScreen(
              id: content.id,
              type: content.type,
            ),
          ),
        );
        break;
      default:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unknown content type')),
        );
    }
  }

  void _navigateToViewAll(
    BuildContext context,
    String title,
    List<BasicContent> list,
    ContentFilter filter,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ViewAllScreen(
          title: title,
          contentList: list,
          contentFilter: filter,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        title: Align(
          alignment: Alignment.topLeft,
          child: Text(
            'Upcomes TV',
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: mq.width * 0.04),
            child: Image.asset(
              'assets/images/adaptive_logo_icon.png',
              height: mq.height * 0.06,
              width: mq.width * 0.14,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
      body: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, state) {
          // --- LOADING STATE ---
          if (state.status == HomeStatus.loading) {
            return Center(
              child: CircularProgressIndicator(
                color: Theme.of(context).colorScheme.primary,
              ),
            );
          }

          // --- ERROR STATE ---
          if (state.status == HomeStatus.error) {
            return Center(
              child: Text(state.errorMessage ?? 'An error occurred'),
            );
          }

          // --- SUCCESS STATE ---
          final isFiltered = state.selectedFilter != ContentFilter.all;
          final verticalContentList = _getVerticalContentList(state);

          final recommendations = state.topPicks.take(20).toList();
          final movies = state.movies.take(40).toList();
          final series = state.series.take(40).toList();
          final liveChannels = state.liveChannels.take(40).toList();

          return SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: mq.height * 0.02),

                // FEATURED BANNER
                FeaturedBanner(
                  banners: state.featuredBanners,
                  onBannerTap: (content) => _handleContentTap(context, content),
                ),

                if (!isFiltered) ...[
                  // CONTINUE WATCHING
                  if (state.continueWatching.isNotEmpty)
                    ContentListSection(
                      title: 'Continue Watching',
                      contentList: state.continueWatching,
                      onItemTap: (content) => _handleContentTap(context, content),
                      showRemoveIcons: true,
                      onRemoveItem: (content) {
                        context
                            .read<HomeBloc>()
                            .add(home_events.RemoveContinueWatchingEvent(content));
                      },
                    ),

                  // RECOMMENDATIONS
                  if (recommendations.isNotEmpty)
                    ContentListSection(
                      title: 'Recommendations',
                      contentList: recommendations,
                      onItemTap: (content) => _handleContentTap(context, content),
                    ),

                  // MOVIES
                  if (movies.isNotEmpty)
                    ContentListSection(
                      title: 'Movies',
                      contentList: movies,
                      onItemTap: (content) => _handleContentTap(context, content),
                      onViewAll: () => _navigateToViewAll(
                        context,
                        'Movies',
                        state.movies,
                        ContentFilter.movies,
                      ),
                    ),

                  // SERIES
                  if (series.isNotEmpty)
                    ContentListSection(
                      title: 'Series',
                      contentList: series,
                      onItemTap: (content) => _handleContentTap(context, content),
                      onViewAll: () => _navigateToViewAll(
                        context,
                        'Series',
                        state.series,
                        ContentFilter.series,
                      ),
                    ),

                  // LIVE CHANNELS
                  if (liveChannels.isNotEmpty)
                    ContentListSection(
                      title: 'Live Channels',
                      contentList: liveChannels,
                      onItemTap: (content) => _handleContentTap(context, content),
                      onViewAll: () => _navigateToViewAll(
                        context,
                        'Live Channels',
                        state.liveChannels,
                        ContentFilter.liveChannels,
                      ),
                    ),
                ],

                // FILTERED CONTENT (VERTICAL VIEW)
                if (isFiltered)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: mq.width * 0.04),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'All ${state.selectedFilter.name.toUpperCase()}',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: verticalContentList.length,
                          itemBuilder: (context, index) {
                            final content = verticalContentList[index];
                            return ListTile(
                              title: Text(content.name),
                              subtitle: Text(content.type),
                              leading: Icon(
                                content.isFavourite
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                color:
                                    content.isFavourite ? Colors.red : Colors.grey,
                              ),
                              onTap: () => _handleContentTap(context, content),
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                SizedBox(height: mq.height * 0.05),
              ],
            ),
          );
        },
      ),
    );
  }
}
