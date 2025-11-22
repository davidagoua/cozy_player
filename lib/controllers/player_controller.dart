import 'package:get/get.dart';
import 'package:just_audio/just_audio.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:just_audio_background/just_audio_background.dart';

class PlayerController extends GetxController {
  final audioQuery = OnAudioQuery();
  final audioPlayer = AudioPlayer();

  var songs = <SongModel>[].obs;
  var isPlaying = false.obs;
  var currentSongIndex = (-1).obs;
  var duration = Duration.zero.obs;
  var position = Duration.zero.obs;

  SongModel? get currentSong => 
      currentSongIndex.value != -1 ? songs[currentSongIndex.value] : null;

  @override
  void onInit() {
    super.onInit();
    checkPermission();
    setupPlayerListeners();
  }

  void setupPlayerListeners() {
    audioPlayer.playerStateStream.listen((state) {
      isPlaying.value = state.playing;
    });

    audioPlayer.durationStream.listen((d) {
      duration.value = d ?? Duration.zero;
    });

    audioPlayer.positionStream.listen((p) {
      position.value = p;
    });
    
    // Auto play next song
    audioPlayer.processingStateStream.listen((state) {
      if (state == ProcessingState.completed) {
        playNext();
      }
    });
  }

  Future<void> checkPermission() async {
    // Request multiple permissions to cover different Android versions
    Map<Permission, PermissionStatus> statuses = await [
      Permission.storage,
      Permission.audio, // For Android 13+
    ].request();

    if (statuses[Permission.storage]?.isGranted == true || 
        statuses[Permission.audio]?.isGranted == true) {
      fetchSongs();
    } else {
      // Simple retry or just log for now
      print("Permissions not granted");
    }
  }

  Future<void> fetchSongs() async {
    try {
      songs.value = await audioQuery.querySongs(
        ignoreCase: true,
        orderType: OrderType.ASC_OR_SMALLER,
        sortType: null,
        uriType: UriType.EXTERNAL,
      );
    } catch (e) {
      print("Error fetching songs: $e");
    }
  }

  void playSong(String? uri, int index) {
    if (uri == null) return;
    currentSongIndex.value = index;

    try {
      audioPlayer.setAudioSource(AudioSource.uri(
        Uri.parse(uri),
        tag: MediaItem(
          id: index.toString(),
          album: songs[index].album ?? "Unknown Album",
          title: songs[index].title,
          artist: songs[index].artist ?? "Unknown Artist",
          artUri: null, // Can be added if we have a file path
        ),
      ));
      audioPlayer.play();
      isPlaying.value = true;
    } catch (e) {
      print("Error playing song: $e");
    }
  }

  void pause() {
    audioPlayer.pause();
    isPlaying.value = false;
  }

  void resume() {
    audioPlayer.play();
    isPlaying.value = true;
  }
  
  void playNext() {
    if (currentSongIndex.value < songs.length - 1) {
      int nextIndex = currentSongIndex.value + 1;
      playSong(songs[nextIndex].uri, nextIndex);
    }
  }
  
  void playPrevious() {
    if (currentSongIndex.value > 0) {
      int prevIndex = currentSongIndex.value - 1;
      playSong(songs[prevIndex].uri, prevIndex);
    }
  }
  
  void seek(Duration position) {
    audioPlayer.seek(position);
  }
}
