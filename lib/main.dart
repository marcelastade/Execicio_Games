import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:carousel_slider/carousel_slider.dart';
 
void main() {
  runApp(const GamesApp());
}

class GamesApp extends StatelessWidget {
  const GamesApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Games App',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const HomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// Configuração da API centralizada
class ApiConfig {
  static const String baseUrl =
      "https://videogames-api-bbf46be3e1a8.herokuapp.com";

  static String games() => "$baseUrl/games";
  static String gameById(int id) => "$baseUrl/games/$id";
  static String banners() => "$baseUrl/banners";
}

// Modelo de Jogo
class Game {
  final int id;
  final String title;
  final String platform;
  final int releaseYear;
  final String imageUrl;

  Game({
    required this.id,
    required this.title,
    required this.platform,
    required this.releaseYear,
    required this.imageUrl,
  });

  factory Game.fromJson(Map<String, dynamic> json) {
    return Game(
      id: json['id'],
      title: json['title'],
      platform: json['platform'],
      releaseYear: json['releaseYear'],
      imageUrl: json['imageUrl'],
    );
  }
}

class _HomePageState extends State<HomePage> {
  List<Game> games = [];
  List<String> banners = [];

  @override
  void initState() {
    super.initState();
    fetchGames();
    fetchBanners();
  }

  Future<void> fetchGames() async {
    final response = await http.get(Uri.parse(ApiConfig.games()));
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      setState(() {
        games = data.map((e) => Game.fromJson(e)).toList();
      });
    }
  }

  Future<void> fetchBanners() async {
    final response = await http.get(Uri.parse(ApiConfig.banners()));
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      setState(() {
        banners = List<String>.from(data);
      });
    }
  }

  void goToForm({Game? game}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => GameFormPage(game: game)),
    );
    fetchGames();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Jogos 🎮")),
      body: Column(
        children: [
          if (banners.isNotEmpty)
            CarouselSlider(
              options: CarouselOptions(
                height: 180,
                autoPlay: true,
                enlargeCenterPage: true,
              ),
              items: banners.map((url) {
                return Builder(
                  builder: (context) {
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        url,
                        fit: BoxFit.cover,
                        width: double.infinity,
                      ),
                    );
                  },
                );
              }).toList(),
            ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              itemCount: games.length,
              itemBuilder: (context, index) {
                final game = games[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => goToForm(game: game),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              game.imageUrl,
                              width: 64,
                              height: 64,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(
                                    width: 64,
                                    height: 64,
                                    alignment: Alignment.center,
                                    child: const Icon(Icons.videogame_asset),
                                  ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  game.title,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  "${game.platform} • Ano: ${game.releaseYear}",
                                  style: TextStyle(color: Colors.grey[700]),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios, size: 16),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => goToForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class GameFormPage extends StatefulWidget {
  final Game? game;
  const GameFormPage({super.key, this.game});

  @override
  State<GameFormPage> createState() => _GameFormPageState();
}

class _GameFormPageState extends State<GameFormPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController titleController = TextEditingController();
  final TextEditingController platformController = TextEditingController();
  final TextEditingController releaseYearController = TextEditingController();
  final TextEditingController imageUrlController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.game != null) {
      titleController.text = widget.game!.title;
      platformController.text = widget.game!.platform;
      releaseYearController.text = widget.game!.releaseYear.toString();
      imageUrlController.text = widget.game!.imageUrl;
    }
  }

  Future<void> saveGame() async {
    if (_formKey.currentState!.validate()) {
      final Map<String, dynamic> data = {
        "title": titleController.text,
        "platform": platformController.text,
        "releaseYear": int.tryParse(releaseYearController.text) ?? 0,
        "imageUrl": imageUrlController.text,
      };
      if (widget.game == null) {
        await http.post(
          Uri.parse(ApiConfig.games()),
          headers: {"Content-Type": "application/json"},
          body: json.encode(data),
        );
      } else {
        await http.put(
          Uri.parse(ApiConfig.gameById(widget.game!.id)),
          headers: {"Content-Type": "application/json"},
          body: json.encode(data),
        );
      }
      if (mounted) Navigator.pop(context);
    }
  }

  Future<void> deleteGame() async {
    if (widget.game == null) return;
    final response = await http.delete(
      Uri.parse(ApiConfig.gameById(widget.game!.id)),
    );
    if (response.statusCode == 200) {
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.game != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? "Editar Jogo" : "Novo Jogo")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: titleController,
                decoration: const InputDecoration(labelText: "Título"),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Preencha o título' : null,
              ),
              TextFormField(
                controller: platformController,
                decoration: const InputDecoration(labelText: "Plataforma"),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Preencha a plataforma' : null,
              ),
              TextFormField(
                controller: releaseYearController,
                decoration: const InputDecoration(
                  labelText: "Ano de lançamento",
                ),
                keyboardType: TextInputType.number,
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Preencha o ano' : null,
              ),
              TextFormField(
                controller: imageUrlController,
                decoration: const InputDecoration(labelText: "URL da Imagem"),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Preencha a URL' : null,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 10),
              if (imageUrlController.text.isNotEmpty)
                Image.network(
                  imageUrlController.text,
                  height: 150,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.broken_image, size: 80),
                ),
              const SizedBox(height: 20),
              ElevatedButton(onPressed: saveGame, child: const Text("Salvar")),
              if (isEditing) ...[
                const SizedBox(height: 10),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  onPressed: deleteGame,
                  child: const Text("Excluir"),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
