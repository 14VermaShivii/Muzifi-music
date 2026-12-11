import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

void main() {
  runApp(const MuzifiApp());
}

class MuzifiApp extends StatelessWidget {
  const MuzifiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MUZIFI',
      theme: ThemeData.dark(),
      home: const MusicPlayerScreen(),
    );
  }
}

class MusicPlayerScreen extends StatefulWidget {
  const MusicPlayerScreen({super.key});

  @override
  State<MusicPlayerScreen> createState() => _MusicPlayerScreenState();
}

class _MusicPlayerScreenState extends State<MusicPlayerScreen> {
  final AudioPlayer player = AudioPlayer();

  int currentIndex = 0;
  double volume = 1.0;
  bool isLoading = false;

  final List<Map<String, String>> songs = [
    {
      'title': 'Song One',
      'artist': 'MUZIFI Music',
      'path': 'assets/music/song1.mp3',
    },
    {
      'title': 'Song Two',
      'artist': 'MUZIFI Music',
      'path': 'assets/music/song2.mp3',
    },
    {
      'title': 'Song Three',
      'artist': 'MUZIFI Music',
      'path': 'assets/music/song3.mp3',
    },
    {
      'title': 'Song Four',
      'artist': 'MUZIFI Music',
      'path': 'assets/music/song4.mp3',
    },
    {
      'title': 'Song Five',
      'artist': 'MUZIFI Music',
      'path': 'assets/music/song5.mp3',
    },
  ];

  @override
  void initState() {
    super.initState();
    loadSong(0);
  }

  Future<void> loadSong(int index) async {
    if (index < 0 || index >= songs.length) return;

    setState(() {
      currentIndex = index;
      isLoading = true;
    });

    try {
      await player.setAsset(songs[index]['path']!);
      await player.setVolume(volume);
      await player.play();
    } catch (e) {
      debugPrint('Audio Error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Song load nahi hua: $e')));
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> playPause() async {
    if (player.playing) {
      await player.pause();
    } else {
      if (player.processingState == ProcessingState.completed) {
        await player.seek(Duration.zero);
      }
      await player.play();
    }
  }

  Future<void> nextSong() async {
    int nextIndex = (currentIndex + 1) % songs.length;
    await loadSong(nextIndex);
  }

  Future<void> previousSong() async {
    int previousIndex = (currentIndex - 1 + songs.length) % songs.length;
    await loadSong(previousIndex);
  }

  String formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    return '${twoDigits(duration.inMinutes)}:${twoDigits(duration.inSeconds.remainder(60))}';
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentSong = songs[currentIndex];

    return Scaffold(
      backgroundColor: const Color(0xFF100D20),
      appBar: AppBar(
        backgroundColor: const Color(0xFF100D20),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'MUZIFI',
          style: TextStyle(
            color: Colors.purpleAccent,
            fontSize: 26,
            fontWeight: FontWeight.bold,
            letterSpacing: 4,
          ),
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 10),

              const Text(
                'NOW PLAYING',
                style: TextStyle(
                  color: Colors.white54,
                  letterSpacing: 3,
                  fontSize: 13,
                ),
              ),

              const SizedBox(height: 25),

              Container(
                height: 230,
                width: 230,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  gradient: const LinearGradient(
                    colors: [Colors.deepPurple, Colors.purpleAccent],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.purpleAccent.withOpacity(0.3),
                      blurRadius: 30,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.music_note,
                  size: 120,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 30),

              Text(
                currentSong['title']!,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                currentSong['artist']!,
                style: const TextStyle(color: Colors.white54, fontSize: 16),
              ),

              const SizedBox(height: 25),

              StreamBuilder<Duration>(
                stream: player.positionStream,
                builder: (context, snapshot) {
                  final position = snapshot.data ?? Duration.zero;
                  final duration = player.duration ?? Duration.zero;

                  final maxValue = duration.inMilliseconds > 0
                      ? duration.inMilliseconds.toDouble()
                      : 1.0;

                  final sliderValue = position.inMilliseconds
                      .toDouble()
                      .clamp(0.0, maxValue)
                      .toDouble();

                  return Column(
                    children: [
                      Slider(
                        value: sliderValue,
                        min: 0,
                        max: maxValue,
                        activeColor: Colors.purpleAccent,
                        inactiveColor: Colors.white24,
                        onChanged: (value) {
                          player.seek(Duration(milliseconds: value.toInt()));
                        },
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              formatDuration(position),
                              style: const TextStyle(color: Colors.white54),
                            ),
                            Text(
                              formatDuration(duration),
                              style: const TextStyle(color: Colors.white54),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 15),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: previousSong,
                    icon: const Icon(Icons.skip_previous),
                    iconSize: 45,
                    color: Colors.white,
                  ),

                  const SizedBox(width: 20),

                  CircleAvatar(
                    radius: 32,
                    backgroundColor: Colors.purpleAccent,
                    child: isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : StreamBuilder<PlayerState>(
                            stream: player.playerStateStream,
                            builder: (context, snapshot) {
                              final playing = snapshot.data?.playing ?? false;

                              return IconButton(
                                onPressed: playPause,
                                icon: Icon(
                                  playing ? Icons.pause : Icons.play_arrow,
                                  color: Colors.white,
                                  size: 38,
                                ),
                              );
                            },
                          ),
                  ),

                  const SizedBox(width: 20),

                  IconButton(
                    onPressed: nextSong,
                    icon: const Icon(Icons.skip_next),
                    iconSize: 45,
                    color: Colors.white,
                  ),
                ],
              ),

              const SizedBox(height: 25),

              Row(
                children: [
                  const Icon(Icons.volume_down, color: Colors.white70),
                  Expanded(
                    child: Slider(
                      value: volume,
                      min: 0,
                      max: 1,
                      activeColor: Colors.purpleAccent,
                      onChanged: (value) {
                        setState(() {
                          volume = value;
                        });
                        player.setVolume(value);
                      },
                    ),
                  ),
                  const Icon(Icons.volume_up, color: Colors.white70),
                ],
              ),

              const SizedBox(height: 20),

              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'PLAYLIST',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
              ),

              const SizedBox(height: 10),

              ...List.generate(songs.length, (index) {
                final isSelected = currentIndex == index;

                return Card(
                  color: isSelected
                      ? const Color(0xFF38245B)
                      : const Color(0xFF1D1930),
                  child: ListTile(
                    leading: Icon(
                      isSelected ? Icons.equalizer : Icons.music_note,
                      color: Colors.purpleAccent,
                    ),
                    title: Text(
                      songs[index]['title']!,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                    subtitle: Text(
                      songs[index]['artist']!,
                      style: const TextStyle(color: Colors.white54),
                    ),
                    trailing: isSelected
                        ? const Icon(
                            Icons.graphic_eq,
                            color: Colors.purpleAccent,
                          )
                        : const Icon(Icons.play_arrow, color: Colors.white70),
                    onTap: () => loadSong(index),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
