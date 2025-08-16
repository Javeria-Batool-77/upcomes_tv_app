import 'package:flutter/material.dart';
import 'package:upcomes_tv_app/models/favourites_model.dart';

// 1. ✅ ADD onTap callback for detail screen navigation
typedef ContentTapCallback = void Function(
  String contentId,
  String streamType,
  bool isFavorite,
);

class FavouriteItemCard extends StatelessWidget {
  // 1. ✅ CORRECTION: Use the correct model
  final FavoriteContentProjection item;
  final VoidCallback onRemoveFromFavourites;
  final ContentTapCallback onContentTap; // New callback

  const FavouriteItemCard({
    super.key,
    required this.item,
    required this.onRemoveFromFavourites,
    required this.onContentTap, // New required parameter
  });

  // Helper method to get the correct image URL based on content type
  String _getImageUrl() {
    // 2. ✅ CORRECTION: Use streamIcon for 'movie'/'channel' or cover for 'series'
    final image = item.streamType == 'series' ? item.cover : item.streamIcon;
    
    if (image != null && image.isNotEmpty) {
      return image;
    }
    // Safe image handling — use fallback if null or empty
    return 'https://via.placeholder.com/300x450?text=No+Image';
  }

  @override
  Widget build(BuildContext context) {
    final Size mq = MediaQuery.of(context).size;
    final String imageUrl = _getImageUrl();

    // 3. ✅ WRAP in GestureDetector for tap functionality
    return GestureDetector(
      onTap: () => onContentTap(
        item.contentId,
        item.streamType,
        item.isFavorite, // Pass the favorite status
      ),
      child: Container(
        margin: EdgeInsets.all(mq.width * 0.02),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🔹 Image section with remove icon
            Expanded(
              flex: 3,
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(10)),
                    child: Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          color: Colors.grey.shade800,
                          alignment: Alignment.center,
                          child: const CircularProgressIndicator(color: Colors.white),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) =>
                          _buildImagePlaceholder(context, mq),
                    ),
                  ),
                  Positioned(
                    top: 5,
                    right: 5,
                    child: IconButton(
                      // Icon indicates it IS a favorite (i.e., remove action)
                      icon: Icon(
                        Icons.favorite,
                        color: Theme.of(context).colorScheme.primary,
                        size: 28,
                      ),
                      onPressed: onRemoveFromFavourites,
                      tooltip: 'Remove from Favourites',
                    ),
                  ),
                ],
              ),
            ),

            // 🔹 Title and Type section
            Expanded(
              flex: 1,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: mq.width * 0.03,
                  vertical: mq.height * 0.01,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      item.name,
                      style: TextStyle(
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                        fontSize: mq.width * 0.04,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: mq.height * 0.005),
                    Text(
                      // 2. ✅ CORRECTION: Use streamType for content type
                      item.streamType.toUpperCase(),
                      style: TextStyle(
                        color: Theme.of(context).textTheme.bodySmall?.color,
                        fontSize: mq.width * 0.03,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 🔹 Fallback image for broken/missing URLs
  Widget _buildImagePlaceholder(BuildContext context, Size mq) {
    return Container(
      color: Colors.grey.shade800,
      alignment: Alignment.center,
      child: Icon(
        Icons.tv,
        color: Theme.of(context).iconTheme.color,
        size: mq.width * 0.1,
      ),
    );
  }
}