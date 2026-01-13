import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: PokemonListScreen(),
    );
  }
}
// 1st Screenโหลดข้อมูล
class PokemonListScreen extends StatefulWidget {
  const PokemonListScreen({super.key});

  @override
  State<PokemonListScreen> createState() => _PokemonListScreenState();
}

class _PokemonListScreenState extends State<PokemonListScreen> {
  List<dynamic> pokemons = [];
  int offset = 0;
  bool isLoading = false;
  bool isGrid = false;//สลับlist/grid
  final int limit = 20;

  @override
  void initState() {
    super.initState();
    getData();
  }

  //รองรับการโหลดข้อมูลเพิ่มเติม (Load more) ในหน้าแรก
  Future<void> getData() async {
    if (isLoading) return;
    isLoading = true;

    final url =
        'https://pokeapi.co/api/v2/pokemon?limit=$limit&offset=$offset';

    try {
      final response = await http.get(Uri.parse(url));
      final jsonData = jsonDecode(response.body);

      //โหลด Pokémon ทีละ 20 ตัว
      setState(() {
        pokemons.addAll(jsonData['results']);
        offset += limit;
      });
    } catch (e) {
      debugPrint(e.toString());
    }

    isLoading = false;
  }

  //หน้ารายการให้แสดงชื่อและหมายเลขโปเกม่อน
  int getPokemonId(String url) {
    final uri = Uri.parse(url);
    return int.parse(uri.pathSegments[uri.pathSegments.length - 2]);
  }

  //Image URL
  String getPokemonImage(int id) {
    return 'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/$id.png';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pokémon'),
        actions: [

          //สลับlist/grid
          IconButton(
            icon: Icon(isGrid ? Icons.list : Icons.grid_view),
            onPressed: () {
              setState(() {
                isGrid = !isGrid;
              });
            },
          ),
        ],
      ),
      body: NotificationListener<ScrollNotification>(
        onNotification: (scrollInfo) {
          if (!isLoading &&
              scrollInfo.metrics.pixels ==
                  scrollInfo.metrics.maxScrollExtent) {
            getData();
          }
          return false;
        },
        child: isGrid ? buildGridView() : buildListView(),
      ),
    );
  }

  Widget buildListView() {
    return ListView.builder(
      itemCount: pokemons.length,
      itemBuilder: (context, index) {
        final pokemon = pokemons[index];
        final id = getPokemonId(pokemon['url']);
        return buildPokemonCard(pokemon['name'], id);
      },
    );
  }

  Widget buildGridView() {
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.9,
      ),
      itemCount: pokemons.length,
      itemBuilder: (context, index) {
        final pokemon = pokemons[index];
        final id = getPokemonId(pokemon['url']);
        return buildPokemonCard(pokemon['name'], id);
      },
    );
  }
  //แสดงรูป หมายเลข ชื่อ
  Widget buildPokemonCard(String name, int id) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PokemonDetailScreen(
            name: name,
            id: id,
          ),
        ),
      ),
      child: Card(
        margin: const EdgeInsets.all(10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Hero(
              tag: 'pokemon_$id',
              child: Image.network(
                getPokemonImage(id),
                width: 80,
                height: 80,
              ),
            ),
            const SizedBox(height: 10),
            Text('#$id', style: const TextStyle(color: Color.fromRGBO(9, 9, 9, 1))),
            Text(
              name.toUpperCase(),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}


// 2nd Screen : Pokemon Detail
class PokemonDetailScreen extends StatefulWidget {
  final String name;
  final int id;

  const PokemonDetailScreen({
    super.key,
    required this.name,
    required this.id,
  });

  @override
  State<PokemonDetailScreen> createState() => _PokemonDetailScreenState();
}

class _PokemonDetailScreenState extends State<PokemonDetailScreen> {
  Map<String, dynamic>? detail;

  @override
  void initState() {
    super.initState();
    fetchDetail();
  }

  Future<void> fetchDetail() async {
    final response = await http.get(
      Uri.parse('https://pokeapi.co/api/v2/pokemon/${widget.id}'),
    );

    setState(() {
      detail = jsonDecode(response.body);
    });
  }

  String getPokemonImage(int id) {
    return 'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/$id.png';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.name.toUpperCase()),
      ),
      body: detail == null
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 20),

                  Hero(
                    tag: 'pokemon_${widget.id}',
                    child: Image.network(
                      getPokemonImage(widget.id),
                      height: 200,
                    ),
                  ),

                  const SizedBox(height: 10),
                  Text('#${widget.id}',
                      style: const TextStyle(color: Color.fromARGB(255, 1, 1, 1))),
                  Text(
                    widget.name.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 20),

                  Card(
                    margin: const EdgeInsets.all(16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          buildInfoRow(
                              'Height', detail!['height'].toString()),
                          buildInfoRow(
                              'Weight', detail!['weight'].toString()),
                          const SizedBox(height: 12),

                          const Text(
                            'Types',
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold),
                          ),
                          Wrap(
                            spacing: 8,
                            children: detail!['types']
                                .map<Widget>(
                                  (t) => Chip(
                                    label: Text(t['type']['name']),
                                  ),
                                )
                                .toList(),
                          ),

                          const SizedBox(height: 12),

                          const Text(
                            'Base Stats',
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold),
                          ),
                          Column(
                            children: detail!['stats']
                                .map<Widget>(
                                  (s) => Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 4),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                              s['stat']['name']),
                                        ),
                                        Text(
                                          s['base_stat'].toString(),
                                          style: const TextStyle(
                                              fontWeight:
                                                  FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                                .toList(),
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

  Widget buildInfoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style:
                  const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Text(value),
        ],
      ),
    );
  }
}
