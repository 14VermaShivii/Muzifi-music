
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

void main() {
  runApp(const MuzifiApp());
}

class Song {
  final String name;
  final String path;

  const Song({
    required this.name,
    required this.path,
  });
}

class MuzifiApp extends StatelessWidget {
  const MuzifiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MUZIFI',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF100D20),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF9B5DE5),
          brightness: Brightness.dark,
        ),
      ),
      home: const MusicHomePage(),
    );
  }
}

class MusicHomePage extends StatefulWidget {
  const MusicHomePage({super.key});

  @override
  State<MusicHomePage> createState() => _MusicHomePageState();
}

class _MusicHomePageState extends State<MusicHomePage> {
  final AudioPlayer player = AudioPlayer();

  final List<Song> songs = const [
    Song(name: 'Song 1', path: 'assets/music/song1.mp3'),
    Song(name: 'Song 2', path: 'assets/music/song2.mp3'),
    Song(name: 'Song 3', path: 'assets/music/song3.mp3'),
    Song(name: 'Song 4', path: 'assets/music/song4.mp3'),
    Song(name: 'Song 5', path: 'assets/music/song5.mp3'),
  ];

  int currentIndex = 0;
  double volume = 0.7;
  bool isLoading = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    player.setVolume(volume);
  }

  Future<void> playSong(int index) async {
    if (index < 0 || index >= songs.length) return;

    setState(() {
      currentIndex = index;
      isLoading = true;
      errorMessage = null;
    });

    try {
      await player.stop();

      await player.setAudioSource(
        AudioSource.asset(songs[index].path),
      );

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      // Start playback without waiting for the whole song to finish.
      unawaited(player.play());
    } catch (e) {
      debugPrint('AUDIO ERROR: $e');

      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = 'Unable to load song. Check the MP3 file.';
      });
    }
  }

  Future<void> togglePlay() async {
    try {
      if (player.playing) {
        await player.pause();
      } else if (player.processingState == ProcessingState.completed) {
        await player.seek(Duration.zero);
        unawaited(player.play());
      } else if (player.processingState == ProcessingState.idle) {
        await playSong(currentIndex);
      } else {
        unawaited(player.play());
      }
    } catch (e) {
      debugPrint('PLAYER ERROR: $e');
    }
  }

  Future<void> nextSong() async {
    int next = (currentIndex + 1) % songs.length;
    await playSong(next);
  }

  Future<void> previousSong() async {
    int previous = (currentIndex - 1 + songs.length) % songs.length;
    await playSong(previous);
  }

  Future<void> changeVolume(double value) async {
    setState(() {
      volume = value;
    });
    await player.setVolume(value);
  }

  String formatDuration(Duration? duration) {
    if (duration == null) return '00:00';

    String minutes =
        duration.inMinutes.toString().padLeft(2, '0');
    String seconds =
        (duration.inSeconds % 60).toString().padLeft(2, '0');

    return '$minutes:$seconds';
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF100D20),
        centerTitle: true,
        title: const Text(
          'MUZIFI',
          style: TextStyle(
            color: Color(0xFFC77DFF),
            fontSize: 26,
            fontWeight: FontWeight.bold,
            letterSpacing: 3,
          ),
        ),
      ),

      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 22),

            const Text(
              'YOUR MUSIC. YOUR WORLD.',
              style: TextStyle(
                color: Colors.white54,
                letterSpacing: 2,
                fontSize: 12,
              ),
            ),

            const SizedBox(height: 25),

            Container(
              height: 175,
              width: 175,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(35),
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF9B5DE5),
                    Color(0xFF5A189A),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF9B5DE5).withOpacity(0.3),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: const Icon(
                Icons.headphones_rounded,
                size: 90,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 20),

            Text(
              songs[currentIndex].name,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 5),

            const Text(
              'MUZIFI AUDIO PLAYER',
              style: TextStyle(
                color: Colors.white54,
                fontSize: 12,
                letterSpacing: 1,
              ),
            ),

            const SizedBox(height: 15),

            // Song progress and duration
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: StreamBuilder<Duration>(
                stream: player.positionStream,
                builder: (context, positionSnapshot) {
                  final position =
                      positionSnapshot.data ?? Duration.zero;

                  return StreamBuilder<Duration?>(
                    stream: player.durationStream,
                    builder: (context, durationSnapshot) {
                      final duration =
                          durationSnapshot.data ?? Duration.zero;

                      final maxValue =
                          duration.inMilliseconds > 0
                              ? duration.inMilliseconds.toDouble()
                              : 1.0;

                      final currentValue = position.inMilliseconds
                          .toDouble()
                          .clamp(0.0, maxValue);

                      return Column(
                        children: [
                          Slider(
                            value: currentValue,
                            max: maxValue,
                            activeColor: const Color(0xFFC77DFF),
                            inactiveColor: Colors.white24,
                            onChanged: duration.inMilliseconds > 0
                                ? (value) {
                                    player.seek(
                                      Duration(
                                        milliseconds: value.toInt(),
                                      ),
                                    );
                                  }
                                : null,
                          ),
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Text(formatDuration(position)),
                              Text(formatDuration(duration)),
                            ],
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),

            const SizedBox(height: 10),

            // Previous, Play/Pause, Next
            StreamBuilder<PlayerState>(
              stream: player.playerStateStream,
              builder: (context, snapshot) {
                final playing = snapshot.data?.playing ?? false;

                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: previousSong,
                      icon: const Icon(Icons.skip_previous_rounded),
                      iconSize: 45,
                    ),

                    const SizedBox(width: 15),

                    CircleAvatar(
                      radius: 32,
                      backgroundColor: const Color(0xFF9B5DE5),
                      child: IconButton(
                        onPressed: togglePlay,
                        icon: Icon(
                          playing
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 38,
                        ),
                      ),
                    ),

                    const SizedBox(width: 15),

                    IconButton(
                      onPressed: nextSong,
                      icon: const Icon(Icons.skip_next_rounded),
                      iconSize: 45,
                    ),
                  ],
                );
              },
            ),

            if (isLoading)
              const Padding(
                padding: EdgeInsets.all(8),
                child: CircularProgressIndicator(),
              ),

            if (errorMessage != null)
              Padding(
                padding: const EdgeInsets.all(5),
                child: Text(
                  errorMessage!,
                  style: const TextStyle(color: Colors.redAccent),
                ),
              ),

            const SizedBox(height: 8),

            // Volume control
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () {
                      changeVolume(
                        (volume - 0.1).clamp(0.0, 1.0),
                      );
                    },
                    icon: const Icon(Icons.volume_down),
                  ),

                  Expanded(
                    child: Slider(
                      value: volume,
                      min: 0,
                      max: 1,
                      activeColor: const Color(0xFFC77DFF),
                      onChanged: changeVolume,
                    ),
                  ),

                  IconButton(
                    onPressed: () {
                      changeVolume(
                        (volume + 0.1).clamp(0.0, 1.0),
                      );
                    },
                    icon: const Icon(Icons.volume_up),
                  ),
                ],
              ),
            ),

            const Divider(color: Colors.white12),

            // Playlist heading
            const Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 8,
              ),
              child: Row(
                children: [
                  Text(
                    'PLAYLIST',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
            ),

            // All five songs
            Expanded(
              child: ListView.builder(
                itemCount: songs.length,
                itemBuilder: (context, index) {
                  final selected = index == currentIndex;

                  return ListTile(
                    onTap: () => playSong(index),

                    leading: CircleAvatar(
                      backgroundColor: selected
                          ? const Color(0xFF9B5DE5)
                          : const Color(0xFF29213C),
                      child: Icon(
                        selected
                            ? Icons.graphic_eq
                            : Icons.music_note,
                        color: Colors.white,
                      ),
                    ),

                    title: Text(
                      songs[index].name,
                      style: TextStyle(
                        color: selected
                            ? const Color(0xFFC77DFF)
                            : Colors.white,
                        fontWeight: selected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),

                    subtitle: Text(
                      selected ? 'Now Selected' : 'Audio File',
                      style: const TextStyle(
                        color: Colors.white54,
                      ),
                    ),

                    trailing: selected
                        ? const Icon(
                            Icons.equalizer,
                            color: Color(0xFFC77DFF),
                          )
                        : const Icon(
                            Icons.play_circle_outline,
                            color: Colors.white54,
                          ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
