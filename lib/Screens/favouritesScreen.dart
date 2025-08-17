// lib/Screens/Favourites/favourites_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:upcomes_tv_app/blocs/favourites_bloc/favourites_bloc.dart';
import 'package:upcomes_tv_app/blocs/favourites_bloc/favourites_event.dart';
import 'package:upcomes_tv_app/blocs/favourites_bloc/favourites_state.dart';
import 'package:upcomes_tv_app/main.dart'; // Used for mq (MediaQuery size)
// 1. ✅ Import the specific projection model
import 'package:upcomes_tv_app/models/favourites_model.dart'; 
import 'package:upcomes_tv_app/widgets/cards/favourite_item_card.dart';

// 2. ✅ IMPORT DETAIL SCREENS (Assuming these exist and accept id, type, isFavorite)
import 'package:upcomes_tv_app/Screens/Search_Filter/movie_detail_screen.dart'; 
import 'package:upcomes_tv_app/Screens/Search_Filter/series_detail_screen.dart';
import 'package:upcomes_tv_app/Screens/Search_Filter/live_channel_detail_screen.dart';


class FavouritesScreen extends StatefulWidget {
  const FavouritesScreen({super.key});

  @override
  State<FavouritesScreen> createState() => _FavouritesScreenState();
}

class _FavouritesScreenState extends State<FavouritesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    // 3. ✅ Tab count adjusted to 3 since 'All' tab is often handled by default or is removed
    // Based on your TabBarView, you currently have 3 tabs: Movies, Series, Channels.
    _tabController = TabController(length: 3, vsync: this); 

    // ✅ Load favourites once the screen initializes (bloc already has userId)
    final bloc = context.read<FavouritesBloc>();
    // No need for context.read<LoginBloc>().state.userId check here,
    // as it's initialized globally and the bloc handles the null case.
    bloc.add(const LoadFavourites());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  /// ✅ Remove an item from favourites - uses the new FavoriteContentProjection structure
  void _removeItemFromFavourites(FavoriteContentProjection fav) {
    // 4. ✅ CORRECTION: The event requires an 'image' string for re-creation if added back.
    // We use the available image property from the projection model.
    final image = fav.streamType == 'series' ? fav.cover : fav.streamIcon;
    
    context.read<FavouritesBloc>().add(
          ToggleFavouriteEvent(
            contentId: fav.contentId,
            contentType: fav.streamType, // Use streamType
            name: fav.name,
            image: image ?? '', // Pass the image URL, defaulting to empty string if null
          ),
        );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Removed "${fav.name}" from Favourites')),
    );
  }

  /// 5. ✅ NEW FUNCTION: Handle navigation to detail screens
  void _handleContentTap(
    String contentId,
    String streamType,
    bool isFavorite,
  ) {
    Widget screen;
    
    // Pass contentId (previously 'id') and streamType (previously 'type')
    // AND the current isFavorite status.
    switch (streamType.toLowerCase()) {
      case 'movie':
        screen = MovieDetailScreen(
          id: contentId,
          type: streamType,
        );
        break;
      case 'series':
        screen = SeriesDetailScreen(
          id: contentId,
          type: streamType,
        );
        break;
      case 'live': // Assuming 'channel' maps to 'LiveChannelDetailScreen'
        screen = LiveChannelDetailScreen(
          id: contentId,
          type: streamType,
        );
        break;
      default:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unknown content type')),
        );
        return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    mq = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        title: Align(
          alignment: Alignment.topLeft,
          child: Text(
            'Favourites',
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
      body: BlocBuilder<FavouritesBloc, FavouritesState>(
        builder: (context, state) {
          if (state.status == FavouritesStatus.loading) {
            return Center(
              child: CircularProgressIndicator(
                color: Theme.of(context).colorScheme.primary,
              ),
            );
          } else if (state.status == FavouritesStatus.error) {
            return Center(
              child: Text(
                state.errorMessage ?? 'An unknown error occurred.',
                style: TextStyle(
                  color: Theme.of(context).textTheme.bodyMedium?.color ??
                      Colors.white,
                ),
              ),
            );
          }

          return Column(
            children: [
              TabBar(
                controller: _tabController,
                indicatorColor: Theme.of(context).colorScheme.primary,
                labelColor: Theme.of(context).colorScheme.primary,
                unselectedLabelColor:
                    Theme.of(context).textTheme.bodyMedium?.color,
                labelStyle:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                unselectedLabelStyle: const TextStyle(fontSize: 14),
                // 6. ✅ Tab labels corrected to match TabBarView children
                tabs: const [
                  Tab(text: 'Movies'), 
                  Tab(text: 'Series'), 
                  Tab(text: 'Live TV'), 
                ],
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    // 7. ✅ Use the correct lists from state
                    _buildFavouritesGrid(state.favouriteMovies, 'Movies'),
                    _buildFavouritesGrid(state.favouriteSeries, 'Series'),
                    _buildFavouritesGrid(state.favouriteChannels, 'Live TV'),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// ✅ Build favourites grid for each tab
  // 8. ✅ CORRECTION: List type changed to FavoriteContentProjection
  Widget _buildFavouritesGrid(List<FavoriteContentProjection> items, String type) {
    if (items.isEmpty) {
      return Center(
        child: Text(
          'No favourite $type yet!',
          style: TextStyle(
            color: Theme.of(context).textTheme.bodyMedium?.color,
          ),
        ),
      );
    }

    return GridView.builder(
      padding: EdgeInsets.all(mq.width * 0.03),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: mq.width * 0.02,
        mainAxisSpacing: mq.width * 0.02,
        childAspectRatio: 0.57,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final fav = items[index];
        return FavouriteItemCard(
          item: fav,
          // 9. ✅ Pass the new onTap callback 
          onContentTap: _handleContentTap,
          // 10. ✅ Pass the remove callback using the corrected function
          onRemoveFromFavourites: () => _removeItemFromFavourites(fav),
        );
      },
    );
  }
}