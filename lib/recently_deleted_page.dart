import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ionicons/ionicons.dart';
import 'package:lists/variables.dart';

class RecentlyDeletedPage extends StatelessWidget {
  const RecentlyDeletedPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: Consumer<MyLists>(
          builder: (context, myLists, child) {
            myLists.get(); // Refresh data

            return Column(
              children: [
                // Header
                Container(
                  height: 100,
                  padding: EdgeInsets.symmetric(
                      vertical: 24, horizontal: borderRadius * 2),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Recently Deleted",
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontSize: 28,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1,
                        ),
                      ),
                      IconButton(
                        icon: Icon(Ionicons.arrow_back_outline),
                        onPressed: () => Navigator.pop(context),
                      )
                    ],
                  ),
                ),

                // Clear all button (only show if there are deleted lists)
                if (myLists.deletedLists.isNotEmpty)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: borderRadius * 2),
                    child: SizedBox(
                      width: double.infinity,
                      child: TextButton(
                        onPressed: () => _showClearAllDialog(context, myLists),
                        style: TextButton.styleFrom(
                          backgroundColor: Theme.of(context).colorScheme.error.withOpacity(0.1),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(borderRadius),
                          ),
                        ),
                        child: Text(
                          "Clear All",
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),

                SizedBox(height: borderRadius),

                // Deleted lists
                Expanded(
                  child: myLists.deletedLists.isEmpty
                      ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Ionicons.trash_outline,
                          size: 64,
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
                        ),
                        SizedBox(height: borderRadius),
                        Text(
                          "No recently deleted lists",
                          style: TextStyle(
                            fontSize: 18,
                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                          ),
                        ),
                        SizedBox(height: borderRadius / 2),
                        Text(
                          "Deleted lists will appear here for 30 days",
                          style: TextStyle(
                            fontSize: 14,
                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                      : ListView.builder(
                    padding: EdgeInsets.all(borderRadius),
                    itemCount: myLists.deletedLists.length,
                    itemBuilder: (context, index) {
                      final deletedList = myLists.deletedLists[index];
                      final deletedAt = deletedList.deletedAt ?? DateTime.now();
                      final daysAgo = DateTime.now().difference(deletedAt).inDays;
                      final daysLeft = 30 - daysAgo;

                      return Container(
                        margin: EdgeInsets.only(bottom: borderRadius),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surfaceVariant,
                          borderRadius: BorderRadius.circular(borderRadius),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12,
                              offset: Offset(0, 1),
                              blurRadius: 1,
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: EdgeInsets.all(borderRadius),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          deletedList.title,
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w600,
                                            color: Theme.of(context).colorScheme.onSurface,
                                          ),
                                        ),
                                        SizedBox(height: 4),
                                        Text(
                                          "${deletedList.items.length} items • Deleted ${daysAgo == 0 ? 'today' : '$daysAgo days ago'}",
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                                          ),
                                        ),
                                        if (daysLeft <= 7)
                                          Text(
                                            "Will be permanently deleted in $daysLeft days",
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Theme.of(context).colorScheme.error,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: borderRadius),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextButton.icon(
                                      onPressed: () {
                                        myLists.restoreList(index);
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text("List restored successfully")),
                                        );
                                      },
                                      icon: Icon(Ionicons.refresh_outline, size: 18),
                                      label: Text("Restore"),
                                      style: TextButton.styleFrom(
                                        backgroundColor: Theme.of(context).colorScheme.primary,
                                        foregroundColor: Theme.of(context).colorScheme.onPrimary,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(borderRadius / 2),
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: borderRadius / 2),
                                  TextButton.icon(
                                    onPressed: () => _showDeletePermanentlyDialog(context, myLists, index, deletedList.title),
                                    icon: Icon(Ionicons.trash_outline, size: 18),
                                    label: Text("Delete"),
                                    style: TextButton.styleFrom(
                                      foregroundColor: Theme.of(context).colorScheme.error,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(borderRadius / 2),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _showClearAllDialog(BuildContext context, MyLists myLists) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        backgroundColor: Theme.of(context).colorScheme.surface,
        title: Text("Clear All Recently Deleted?"),
        content: Text("This will permanently delete all ${myLists.deletedLists.length} lists. This action cannot be undone."),
        actions: [
          TextButton(
            child: Text("Cancel"),
            onPressed: () => Navigator.pop(context),
          ),
          TextButton(
            child: Text("Clear All"),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () {
              myLists.clearAllDeleted();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("All recently deleted lists cleared")),
              );
            },
          ),
        ],
      ),
    );
  }

  void _showDeletePermanentlyDialog(BuildContext context, MyLists myLists, int index, String title) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        backgroundColor: Theme.of(context).colorScheme.surface,
        title: Text("Delete Permanently?"),
        content: Text("\"$title\" will be deleted permanently. This action cannot be undone."),
        actions: [
          TextButton(
            child: Text("Cancel"),
            onPressed: () => Navigator.pop(context),
          ),
          TextButton(
            child: Text("Delete"),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () {
              myLists.permanentlyDeleteList(index);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("List deleted permanently")),
              );
            },
          ),
        ],
      ),
    );
  }
}