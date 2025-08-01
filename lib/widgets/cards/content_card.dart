// lib/widgets/content_card.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/content_models/basic_content_model.dart';
import 'package:upcomes_tv_app/blocs/favourites_bloc/favourites_bloc.dart';
import 'package:upcomes_tv_app/blocs/favourites_bloc/favourites_state.dart';
import 'package:upcomes_tv_app/blocs/favourites_bloc/favourites_event.dart';

class ContentCard extends StatelessWidget {
  final BasicContent content;
  final VoidCallback? onTap;

  const ContentCard({
    Key? key,
    required this.content,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context).size;

    // ✅ Check if the image URL is valid, else use fallback
    final String imageUrl = (content.image.isNotEmpty)
        ? content.image
        // ✅ Option 1 — Use a placeholder (recommended)
        : 'assets/images/adaptive_logo_icon.png';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: mq.width * 0.4,
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Colors.grey.shade900,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.4),
              blurRadius: 6,
              offset: const Offset(2, 3),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            // ✅ Thumbnail Image (with safe fallback)
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                imageUrl,
                fit: BoxFit.cover,
                width: double.infinity,
                height: mq.height * 0.25,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    height: mq.height * 0.25,
                    color: Colors.grey.shade800,
                    alignment: Alignment.center,
                    child: const CircularProgressIndicator(color: Colors.white),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: mq.height * 0.25,
                    color: Colors.grey.shade800,
                    alignment: Alignment.center,
                    child: const Icon(Icons.broken_image, color: Colors.white, size: 50),
                  );
                },
              ),
            ),

            // ✅ Gradient Overlay
            Container(
              height: mq.height * 0.25,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withOpacity(0.7),
                    Colors.transparent,
                  ],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
              ),
            ),

            // ✅ Title & Favourite Button
            Positioned(
              bottom: 8,
              left: 8,
              right: 8,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // ✅ Title
                  Expanded(
                    child: Text(
                      content.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  // ✅ Favourite Icon
                  BlocBuilder<FavouritesBloc, FavouritesState>(
                    builder: (context, state) {
                      final allFavourites = [
                        ...state.favouriteMovies,
                        ...state.favouriteSeries,
                        ...state.favouriteChannels,
                      ];

                      final bool isFavourite = allFavourites.any(
                        (fav) => fav.contentId == content.id,
                      );

                      return GestureDetector(
                        onTap: () {
                          context.read<FavouritesBloc>().add(
                                ToggleFavouriteEvent(
                                  contentId: content.id,
                                  contentType: content.type,
                                  name: content.name,
                                  image: content.image,
                                ),
                              );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.black54,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isFavourite
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color:
                                isFavourite ? Colors.redAccent : Colors.white70,
                            size: mq.width * 0.045,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
