// lib/Screens/Search_Filter/searchScreen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:upcomes_tv_app/blocs/search_bloc/search_bloc.dart';
import 'package:upcomes_tv_app/blocs/search_bloc/search_event.dart';
import 'package:upcomes_tv_app/blocs/search_bloc/search_state.dart';
import 'package:upcomes_tv_app/blocs/favourites_bloc/favourites_bloc.dart';
import 'package:upcomes_tv_app/blocs/favourites_bloc/favourites_state.dart';
import 'package:upcomes_tv_app/models/content_models/basic_content_model.dart';
import 'package:upcomes_tv_app/main.dart';
import 'package:upcomes_tv_app/widgets/buttons/content_filter_buttons.dart';
import 'package:upcomes_tv_app/widgets/search_screen_widgets/recent_search_widget.dart';
import 'package:upcomes_tv_app/widgets/cards/content_card.dart';
import 'movie_detail_screen.dart';
import 'series_detail_screen.dart';
import 'live_channel_detail_screen.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favouritesBloc = context.read<FavouritesBloc>();
    return BlocProvider(
      create: (context) => SearchBloc(favouritesBloc: favouritesBloc),
      child: const SearchView(),
    );
  }
}

class SearchView extends StatefulWidget {
  const SearchView({super.key});

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    context.read<SearchBloc>().add(const LoadRecentSearches());
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    context.read<SearchBloc>().add(SearchQueryChanged(_searchController.text));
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
          const SnackBar(content: Text("Unknown content type")),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    mq = MediaQuery.of(context).size;

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: mq.width * 0.05),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Search',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Image.asset(
                  'assets/images/adaptive_logo_icon.png',
                  height: mq.height * 0.06,
                  width: mq.width * 0.14,
                  fit: BoxFit.contain,
                ),
              ],
            ),
          ),
          SizedBox(height: mq.height * 0.02),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: mq.width * 0.05),
            child: TextField(
              controller: _searchController,
              onSubmitted: (value) {
                // ✅ No need to add manually — backend handles it
                if (value.isNotEmpty) {
                  context.read<SearchBloc>().add(SearchQueryChanged(value));
                }
              },
              style: Theme.of(context).textTheme.bodyLarge,
              decoration: InputDecoration(
                hintText: 'Search movies, series & live channels...',
                hintStyle: Theme.of(context).inputDecorationTheme.hintStyle,
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(mq.width * 0.04),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Theme.of(context).cardTheme.color,
                contentPadding:
                    EdgeInsets.symmetric(vertical: mq.height * 0.015),
              ),
            ),
          ),
          SizedBox(height: mq.height * 0.02),
          Expanded(
            child: BlocBuilder<SearchBloc, SearchState>(
              builder: (context, state) {
                return state.query.isEmpty
                    ? _buildRecentSearches(context, state)
                    : _buildSearchResults(context, state);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentSearches(BuildContext context, SearchState state) {
    final recent = state.recentSearches.take(5).toList();

    if (recent.isEmpty) {
      return const Center(child: Text('No recent searches yet.'));
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: mq.width * 0.05),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RecentSearchHeader(
            onClearAll: () {
              context.read<SearchBloc>().add(const ClearAllRecentSearches());
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('All recent searches cleared!')),
              );
            },
          ),
          SizedBox(height: mq.height * 0.02),
          Expanded(
            child: RecentSearchList(
              recentSearches: recent,
              onSearchTermTap: (term) {
                _searchController.text = term;
                context.read<SearchBloc>().add(SearchQueryChanged(term));
              },
              onRemoveTerm: (historyItem) {
                print('🧩 [UI] Remove term pressed: $historyItem');

                final id = historyItem['id']?.toString() ?? historyItem['_id']?.toString() ?? '';
                print('🧩 [UI] Extracted historyId: $id');

                context.read<SearchBloc>().add(DeleteSearchHistoryItem(id));
              },

              mqHeight: mq.height,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResults(BuildContext context, SearchState state) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: mq.width * 0.05),
          child: ContentFilterButtons(
            onFilterSelected: (filter) {
              context.read<SearchBloc>().add(FilterSelected(filter));
            },
            initialFilter: state.selectedFilter,
          ),
        ),
        SizedBox(height: mq.height * 0.02),
        Expanded(child: _buildResultGrid(context, state)),
      ],
    );
  }

  Widget _buildResultGrid(BuildContext context, SearchState state) {
    if (state.status == SearchStatus.searching) {
      return Center(
        child: CircularProgressIndicator(
          color: Theme.of(context).colorScheme.primary,
        ),
      );
    } else if (state.status == SearchStatus.error) {
      return Center(child: Text(state.errorMessage ?? 'An error occurred.'));
    }

    if (state.searchResults.isEmpty) {
      return const Center(child: Text('No results found.'));
    }

    return BlocBuilder<FavouritesBloc, FavouritesState>(
      builder: (context, favState) {
        return GridView.builder(
          padding: EdgeInsets.all(mq.width * 0.03),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: mq.width * 0.02,
            mainAxisSpacing: mq.width * 0.02,
            childAspectRatio: 0.5,
          ),
          itemCount: state.searchResults.length,
          itemBuilder: (context, index) {
            final content = state.searchResults[index];
            return ContentCard(
              content: content,
              onTap: () => _handleContentTap(context, content),
            );
          },
        );
      },
    );
  }
}
