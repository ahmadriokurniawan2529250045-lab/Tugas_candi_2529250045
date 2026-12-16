import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/candi_data.dart';
import '../models/candi.dart';
import '../widgets/animated_entrance.dart';
import '../widgets/item_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isSignedIn = false;

  @override
  void initState() {
    super.initState();
    _loadSignInStatus();
  }

  Future<void> _loadSignInStatus() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _isSignedIn = prefs.getBool('isSignedIn') ?? false;
    });
  }

  Future<void> _openAuthRoute(String routeName) async {
    await Navigator.pushNamed(context, routeName);
    await _loadSignInStatus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Wisata Candi'),
        actions: _isSignedIn
            ? [
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Icon(
                    Icons.account_circle,
                    color: Colors.deepPurple,
                  ),
                ),
              ]
            : [
                TextButton(
                  onPressed: () => _openAuthRoute('/signin'),
                  child: const Text('Sign In'),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: TextButton(
                    onPressed: () => _openAuthRoute('/signup'),
                    child: const Text('Sign Up'),
                  ),
                ),
              ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.85,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            padding: const EdgeInsets.all(8),
            itemCount: candiList.length,
            itemBuilder: (context, index) {
              Candi candi = candiList[index];
              return AnimatedEntrance(
                index: index,
                child: ItemCard(candi: candi),
              );
            },
          ),
        ),
      ),
    );
  }
}
