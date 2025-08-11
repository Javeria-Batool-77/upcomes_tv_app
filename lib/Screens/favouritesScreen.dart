// lib/Screens/Favourites/favourites_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:upcomes_tv_app/blocs/favourites_bloc/favourites_bloc.dart';
import 'package:upcomes_tv_app/blocs/favourites_bloc/favourites_event.dart';
import 'package:upcomes_tv_app/blocs/favourites_bloc/favourites_state.dart';
import 'package:upcomes_tv_app/main.dart';
import 'package:upcomes_tv_app/models/favourites_model.dart';
import 'package:upcomes_tv_app/widgets/cards/favourite_item_card.dart';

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
    _tabController = TabController(length: 3, vsync: this);

    // ✅ Load favourites once the screen initializes (bloc already has userId)
    final bloc = context.read<FavouritesBloc>();
    bloc.add(const LoadFavourites());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  /// ✅ Remove an item from favourites
  void _removeItemFromFavourites(Favourite fav) {
    context.read<FavouritesBloc>().add(
          ToggleFavouriteEvent(
            contentId: fav.contentId,
            contentType: fav.contentType,
            name: fav.name,
            image: fav.image,
          ),
        );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Removed "${fav.name}" from Favourites')),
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
                tabs: const [
                  Tab(text: 'Movies'),
                  Tab(text: 'Series'),
                  Tab(text: 'Live Channels'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildFavouritesGrid(state.favouriteMovies, 'Movies'),
                    _buildFavouritesGrid(state.favouriteSeries, 'Series'),
                    _buildFavouritesGrid(state.favouriteChannels, 'Channels'),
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
  Widget _buildFavouritesGrid(List<Favourite> items, String type) {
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
          onRemoveFromFavourites: () => _removeItemFromFavourites(fav),
        );
      },
    );
  }
}
