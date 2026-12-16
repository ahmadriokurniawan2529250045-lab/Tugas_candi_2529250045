import 'package:material_ui/material_ui.dart';
import '../data/candi_data.dart';
import '../models/candi.dart';
import '../utils/page_routes.dart';
import '../widgets/animated_entrance.dart';
import 'detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  List<Candi> _filteredCandis = candiList;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  void _filterCandis(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredCandis = candiList;
      } else {
        final lowerQuery = query.toLowerCase();
        _filteredCandis = candiList.where((candi) {
          return candi.name.toLowerCase().contains(lowerQuery) ||
              candi.location.toLowerCase().contains(lowerQuery);
        }).toList();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pencarian Candi'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5),
                color: Colors.deepPurple[50],
              ),
              child: TextField(
                controller: _searchController,
                onChanged: _filterCandis,
                autofocus: false,
                decoration: InputDecoration(
                  hintText: 'Cari candi...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    child: _searchQuery.isNotEmpty
                        ? IconButton(
                            key: const ValueKey('clear_btn'),
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              _filterCandis('');
                            },
                          )
                        : const SizedBox.shrink(key: ValueKey('empty_btn')),
                  ),
                  border: InputBorder.none,
                  focusedBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.deepPurple),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: _filteredCandis.isEmpty
                  ? const Center(
                      key: ValueKey('search_empty'),
                      child: Text(
                        'Candi tidak ditemukan',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    )
                  : ListView.builder(
                      key: const ValueKey('search_list'),
                      itemCount: _filteredCandis.length,
                      itemBuilder: (context, index) {
                        final candi = _filteredCandis[index];
                        final heroTag = 'search_${candi.name}';
                        return AnimatedEntrance(
                          key: ValueKey(candi.name),
                          index: index,
                          offset: const Offset(0.05, 0),
                          child: InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                buildAnimatedPageRoute(
                                  DetailScreen(candi: candi, heroTag: heroTag),
                                ),
                              );
                            },
                            child: Card(
                              margin: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 4,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    width: 100,
                                    height: 100,
                                    child: Hero(
                                      tag: heroTag,
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: Image.asset(
                                          candi.imageAsset,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.all(8),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            candi.name,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(candi.location),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
