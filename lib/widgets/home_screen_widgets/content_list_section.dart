// lib/widgets/home_screen_widgets/content_list_section.dart

import 'package:flutter/material.dart';
import '../../models/content_models/basic_content_model.dart';
import 'package:upcomes_tv_app/widgets/cards/content_card.dart';

class ContentListSection extends StatelessWidget {
  final String title;
  final List<BasicContent> contentList;
  final void Function(BasicContent)? onItemTap; // 💡 RENAMED from onContentTap
  final VoidCallback? onViewAll; // ✅ ADDED for View All button
  final bool showRemoveIcons; // ✅ ADDED for Continue Watching
  final void Function(BasicContent)? onRemoveItem; // ✅ ADDED for Continue Watching remove action

  const ContentListSection({
    Key? key,
    required this.title,
    required this.contentList,
    this.onItemTap, // 💡 RENAMED from onContentTap
    this.onViewAll, // ✅ ADDED
    this.showRemoveIcons = false, // ✅ ADDED with default value
    this.onRemoveItem, // ✅ ADDED
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context).size;

    if (contentList.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Title & View All Button
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: mq.width * 0.04,
            vertical: mq.height * 0.01,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: mq.width * 0.05,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (onViewAll != null) // Only show View All if the callback is provided
                GestureDetector(
                  onTap: onViewAll,
                  child: Text(
                    'View All',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontSize: mq.width * 0.035,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ),

        // Horizontal Scrollable List
        SizedBox(
          height: mq.height * 0.28,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: mq.width * 0.02),
            itemCount: contentList.length,
            itemBuilder: (context, index) {
              final item = contentList[index];
              return Stack( // Use Stack to overlay the remove icon
                children: [
                  ContentCard(
                    content: item,
                    // Use the renamed parameter
                    onTap: () => onItemTap?.call(item), 
                  ),
                  if (showRemoveIcons && onRemoveItem != null)
                    Positioned(
                      top: 0,
                      right: 0,
                      child: IconButton(
                        icon: const Icon(Icons.remove_circle, color: Colors.red),
                        onPressed: () => onRemoveItem!.call(item),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}