import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Actividades Flutter',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: Colors.redAccent,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.redAccent,
          elevation: 5,
        ),
      ),
      home: const MenuPage(),
    );
  }
}

// MENU PRINCIPAL
class MenuPage extends StatelessWidget {
  const MenuPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue, Colors.redAccent],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                "Proyecto Flutter",
                style: TextStyle(
                  fontSize: 34,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(
                      blurRadius: 10,
                      color: Colors.black54,
                      offset: Offset(3, 3),
                    )
                  ],
                ),
              ),
              const SizedBox(height: 40),
              _menuButton(
                context,
                "Actividad 1 - Pokémon API",
                Colors.blueAccent,
                Icons.catching_pokemon,
                const PokemonListPage(),
              ),
              const SizedBox(height: 20),
              _menuButton(
                context,
                "Actividad 2 - Dogs API",
                Colors.orangeAccent,
                Icons.pets,
                const DogsApiPage(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _menuButton(
      BuildContext context, String title, Color color, IconData icon, Widget page) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        elevation: 10,
      ),
      onPressed: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => page),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 28, color: Colors.white),
          const SizedBox(width: 10),
          Text(title, style: const TextStyle(fontSize: 20)),
        ],
      ),
    );
  }
}

// =========================
// ACTIVIDAD 1 - POKEMON API
// =========================

class PokemonListPage extends StatefulWidget {
  const PokemonListPage({super.key});

  @override
  _PokemonListPageState createState() => _PokemonListPageState();
}

class _PokemonListPageState extends State<PokemonListPage> {
  List<Map<String, dynamic>> pokemonList = [];
  List<Map<String, dynamic>> filteredList = [];
  bool loading = true;

  TextEditingController searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchPokemons();
  }

  // NUEVA FUNCIÓN OPTIMIZADA
  Future<void> fetchPokemons() async {
    final url = Uri.parse("https://pokeapi.co/api/v2/pokemon?limit=100");

    try {
      final res = await http.get(url);
      final data = json.decode(res.body);

      List results = data["results"];
      List<Map<String, dynamic>> tempList = [];

      for (var i = 0; i < results.length; i++) {
        final p = results[i];
        final id = i + 1;

        tempList.add({
          "name": p["name"],
          "image":
              "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/$id.png",
          "id": id,
        });
      }

      setState(() {
        pokemonList = tempList;
        filteredList = tempList;
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
    }
  }

  void filterPokemon(String text) {
    setState(() {
      filteredList = pokemonList
          .where((p) => p["name"].toLowerCase().contains(text.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.red.shade50,
      appBar: AppBar(
        title: const Text("Pokédex"),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // CAJA DE BUSQUEDA
                Container(
                  margin: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [
                      BoxShadow(
                        blurRadius: 6,
                        color: Colors.black26,
                        offset: Offset(2, 2),
                      )
                    ],
                  ),
                  child: TextField(
                    controller: searchCtrl,
                    onChanged: filterPokemon,
                    decoration: const InputDecoration(
                      hintText: "Buscar Pokémon...",
                      border: InputBorder.none,
                      prefixIcon: Icon(Icons.search),
                      contentPadding: EdgeInsets.all(15),
                    ),
                  ),
                ),

                // LISTA DE POKEMONES
                Expanded(
                  child: ListView.builder(
                    itemCount: filteredList.length,
                    itemBuilder: (_, i) {
                      final p = filteredList[i];
                      return Card(
                        elevation: 5,
                        margin:
                            const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: ListTile(
                          leading: Image.network(
                            p["image"],
                            errorBuilder: (_, __, ___) =>
                                const Icon(Icons.error, color: Colors.red),
                          ),
                          title: Text(
                            p["name"].toUpperCase(),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          trailing: const Icon(Icons.arrow_forward_ios),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => PokemonDetailPage(pokemon: p),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

class PokemonDetailPage extends StatelessWidget {
  final Map<String, dynamic> pokemon;
  const PokemonDetailPage({super.key, required this.pokemon});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.red.shade100,
      appBar: AppBar(title: Text(pokemon["name"].toUpperCase())),
      body: Center(
        child: Card(
          elevation: 10,
          color: Colors.white,
          margin: const EdgeInsets.all(20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.network(
                  pokemon["image"],
                  height: 150,
                  errorBuilder: (_, __, ___) =>
                      const Icon(Icons.error, size: 100),
                ),
                const SizedBox(height: 20),
                Text("ID: ${pokemon["id"]}", style: const TextStyle(fontSize: 20)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ======================
// ACTIVIDAD 2 - DOG API
// ======================

class DogsApiPage extends StatefulWidget {
  const DogsApiPage({super.key});

  @override
  _DogsApiPageState createState() => _DogsApiPageState();
}

class _DogsApiPageState extends State<DogsApiPage> {
  String imageUrl = "";
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchDog();
  }

  Future<void> fetchDog() async {
    setState(() => loading = true);

    final url = Uri.parse("https://dog.ceo/api/breeds/image/random");

    final res = await http.get(url);
    final data = json.decode(res.body);

    setState(() {
      imageUrl = data["message"];
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.orange.shade50,
      appBar: AppBar(
        title: const Text("Dogs API"),
        backgroundColor: Colors.orangeAccent,
      ),
      body: Center(
        child: loading
            ? const CircularProgressIndicator()
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Card(
                    elevation: 10,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25)),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(25),
                      child: Image.network(
                        imageUrl,
                        height: 250,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            const Icon(Icons.error, size: 100),
                        loadingBuilder: (context, child, progress) {
                          if (progress == null) return child;
                          return const Padding(
                            padding: EdgeInsets.all(20),
                            child: CircularProgressIndicator(),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orangeAccent,
                      padding: const EdgeInsets.symmetric(
                          vertical: 14, horizontal: 30),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    onPressed: fetchDog,
                    child: const Text(
                      "Nueva imagen 🐶",
                      style: TextStyle(fontSize: 18),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
