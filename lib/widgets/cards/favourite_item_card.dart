import 'package:flutter/material.dart';
import 'package:upcomes_tv_app/models/favourites_model.dart';

class FavouriteItemCard extends StatelessWidget {
  final Favourite item;
  final VoidCallback onRemoveFromFavourites;

  const FavouriteItemCard({
    super.key,
    required this.item,
    required this.onRemoveFromFavourites,
  });

  @override
  Widget build(BuildContext context) {
    final Size mq = MediaQuery.of(context).size;

    // ✅ Safe image handling — use fallback if null or empty
    final String imageUrl = (item.image.isNotEmpty)
        ? item.image
        // ✅ Option 1 — Generic placeholder
        : 'https://via.placeholder.com/300x450?text=No+Image';
        // ✅ Option 2 — App logo or default image
        // : 'https://your-app-domain.com/assets/logo.png';

    return Container(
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
                    item.contentType.toUpperCase(),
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
    );
  }

  // 🔹 Fallback image for broken/missing URLs
  Widget _buildImagePlaceholder(BuildContext context, Size mq) {
    return Container(
      color: Colors.grey.shade800,
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // ✅ Option 1 — Generic TV icon
          Icon(
            Icons.tv,
            color: Theme.of(context).iconTheme.color,
            size: mq.width * 0.1,
          ),

          // ✅ Option 2 — App logo (test and choose)
          // Image.asset(
          //   'assets/images/app_logo.png',
          //   width: mq.width * 0.25,
          //   fit: BoxFit.contain,
          // ),
        ],
      ),
    );
  }
}
