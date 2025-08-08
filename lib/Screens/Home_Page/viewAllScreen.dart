// lib/screens/view_all_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:upcomes_tv_app/blocs/home_bloc/home_bloc.dart';
import 'package:upcomes_tv_app/blocs/home_bloc/home_event.dart';
import 'package:upcomes_tv_app/blocs/home_bloc/home_state.dart';
import 'package:upcomes_tv_app/models/content_models/basic_content_model.dart';
import 'package:upcomes_tv_app/widgets/cards/content_card.dart';
import 'package:upcomes_tv_app/Screens/Search_Filter/movie_detail_screen.dart';
import 'package:upcomes_tv_app/Screens/Search_Filter/series_detail_screen.dart';
import 'package:upcomes_tv_app/Screens/Search_Filter/live_channel_detail_screen.dart';

class ViewAllScreen extends StatefulWidget {
  final String title;
  final List<BasicContent> contentList;
  final ContentFilter contentFilter;

  const ViewAllScreen({
    super.key,
    required this.title,
    required this.contentList,
    required this.contentFilter,
  });

  @override
  State<ViewAllScreen> createState() => _ViewAllScreenState();
}

class _ViewAllScreenState extends State<ViewAllScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !_isLoadingMore) {
      _loadMoreContent();
    }
  }

  void _loadMoreContent() {
    _isLoadingMore = true;
    final homeBloc = context.read<HomeBloc>();
    final nextPage = (widget.contentList.length ~/ 20) + 1;

    homeBloc.add(
      LoadMoreVerticalContentEvent(
        contentType: widget.contentFilter.name,
        page: nextPage,
      ),
    );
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
    final mq = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
      ),
      body: BlocConsumer<HomeBloc, HomeState>(
        listener: (context, state) {
          // Reset loading flag when new data arrives
          _isLoadingMore = false;
        },
        builder: (context, state) {
          List<BasicContent> listToDisplay = [];

          switch (widget.contentFilter) {
            case ContentFilter.movies:
              listToDisplay = state.movies;
              break;
            case ContentFilter.series:
              listToDisplay = state.series;
              break;
            case ContentFilter.liveChannels:
              listToDisplay = state.liveChannels;
              break;
            default:
              listToDisplay = widget.contentList;
              break;
          }

          if (listToDisplay.isEmpty && state.status == HomeStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          return ListView.builder(
            controller: _scrollController,
            padding: EdgeInsets.symmetric(
              horizontal: mq.width * 0.03,
              vertical: mq.height * 0.02,
            ),
            itemCount: listToDisplay.length + 1,
            itemBuilder: (context, index) {
              if (index < listToDisplay.length) {
                final content = listToDisplay[index];
                return Padding(
                  padding: EdgeInsets.only(bottom: mq.height * 0.02),
                  child: ContentCard(
                    content: content,
                    onTap: () => _handleContentTap(context, content),
                  ),
                );
              } else {
                // Loading indicator at bottom
                return Visibility(
                  visible: _isLoadingMore,
                  child: const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                );
              }
            },
          );
        },
      ),
    );
  }
}
