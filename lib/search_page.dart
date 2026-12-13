import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';
import 'package:lists/recently_deleted_page.dart';
import 'package:lists/search.dart';
import 'package:lists/variables.dart';
import 'package:provider/provider.dart';

/// What to show after a search: a list, and optionally one of its items.
class SearchResult {
  final int list;
  final int? item;

  SearchResult(this.list, [this.item]);
}

class SearchPage extends StatefulWidget {
  const SearchPage({Key? key}) : super(key: key);

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final myLists = context.watch<MyLists>();
    final query = _controller.text;
    final groups = searchLists(myLists.severalLists, myLists.deletedLists, query);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              height: 100,
              padding: EdgeInsets.symmetric(vertical: 24, horizontal: borderRadius),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Ionicons.arrow_back_outline),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      autofocus: true,
                      textInputAction: TextInputAction.search,
                      style: TextStyle(fontSize: 20, color: colors.onSurface),
                      decoration: InputDecoration(
                        hintText: "Search lists",
                        border: InputBorder.none,
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  if (query.isNotEmpty)
                    IconButton(
                      icon: Icon(Ionicons.close_outline),
                      onPressed: () => setState(_controller.clear),
                    ),
                ],
              ),
            ),
            Divider(height: 0),
            Expanded(
              child: query.trim().isNotEmpty && groups.isEmpty
                  ? Center(
                      child: Text(
                        "Nothing found",
                        style: TextStyle(fontSize: 18, color: colors.onSurface.withOpacity(0.6)),
                      ),
                    )
                  : ListView(
                      padding: EdgeInsets.all(borderRadius),
                      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                      children: [for (final g in groups) _group(context, g, query)],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _group(BuildContext context, SearchGroup group, String query) {
    final colors = Theme.of(context).colorScheme;
    final list = group.list;

    return Container(
      margin: EdgeInsets.only(bottom: borderRadius),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.surfaceVariant,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [BoxShadow(color: Colors.black12, offset: Offset(0, 1), blurRadius: 1)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () => _open(context, group),
            child: Padding(
              padding: EdgeInsets.fromLTRB(borderRadius, 12, borderRadius, 8),
              child: Row(
                children: [
                  Expanded(
                    child: _highlighted(
                      list.title,
                      query,
                      TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: colors.onSurface),
                    ),
                  ),
                  if (group.deleted)
                    Text(
                      "In Recently Deleted",
                      style: TextStyle(fontSize: 13, color: colors.onSurface.withOpacity(0.5)),
                    ),
                ],
              ),
            ),
          ),
          for (final i in group.items)
            InkWell(
              onTap: () => _open(context, group, i),
              child: Row(
                children: [
                  Container(
                    margin: EdgeInsets.symmetric(horizontal: borderRadius, vertical: 8),
                    child: Icon(
                      list.checks[i] ? Ionicons.checkbox_outline : Ionicons.square_outline,
                      size: 22,
                      color: colors.onSurface.withOpacity(list.checks[i] ? 0.4 : 1),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: borderRadius),
                      child: _highlighted(
                        list.items[i] as String,
                        query,
                        TextStyle(
                          fontSize: 17,
                          color: colors.onSurface.withOpacity(list.checks[i] ? 0.4 : 1),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          SizedBox(height: 4),
        ],
      ),
    );
  }

  /// [text] with the part matching [query] in bold.
  Widget _highlighted(String text, String query, TextStyle style) {
    final folded = foldForSearch(text);
    final q = foldForSearch(query.trim());
    final start = folded.length == text.length ? folded.indexOf(q) : -1;
    if (q.isEmpty || start == -1) {
      return Text(text, style: style, maxLines: 2, overflow: TextOverflow.ellipsis);
    }
    return Text.rich(
      TextSpan(style: style, children: [
        TextSpan(text: text.substring(0, start)),
        TextSpan(
          text: text.substring(start, start + q.length),
          style: TextStyle(fontWeight: FontWeight.w700, decoration: TextDecoration.underline),
        ),
        TextSpan(text: text.substring(start + q.length)),
      ]),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }

  void _open(BuildContext context, SearchGroup group, [int? item]) {
    if (group.deleted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute<void>(builder: (_) => const RecentlyDeletedPage()),
      );
    } else {
      Navigator.pop(context, SearchResult(group.index, item));
    }
  }
}
