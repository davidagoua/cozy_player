import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:velocity_x/velocity_x.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:animate_do/animate_do.dart';
import '../controllers/player_controller.dart';

class PlayerScreen extends StatelessWidget {
  const PlayerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    var controller = Get.find<PlayerController>();

    var theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.keyboard_arrow_down),
          onPressed: () => Get.back(),
        ),
        title: "Now Playing".text.make(),
        centerTitle: true,
      ),
      body: Obx(
        () => Column(
          children: [
            const Spacer(),
            // Artwork
            FadeInDown(
              child: QueryArtworkWidget(
                id: controller.currentSong?.id ?? 0,
                type: ArtworkType.AUDIO,
                artworkHeight: 300,
                artworkWidth: 300,
                nullArtworkWidget: const Icon(Icons.music_note, size: 150),
              ).box.rounded.shadow2xl.clip(Clip.antiAlias).make(),
            ),
            const Spacer(),
            // Title and Artist
            FadeInUp(
              child: Column(
                children: [
                  controller.currentSong?.title.text.xl2.bold.center.make() ?? "Unknown".text.make(),
                  controller.currentSong?.artist?.text.lg.color(Colors.grey).make() ?? "Unknown Artist".text.make(),
                ],
              ).p16(),
            ),
            // Progress Bar
            FadeInUp(
              delay: const Duration(milliseconds: 200),
              child: Column(
                children: [
                  Slider(
                    min: 0,
                    max: controller.duration.value.inSeconds.toDouble(),
                    value: controller.position.value.inSeconds.toDouble().clamp(0, controller.duration.value.inSeconds.toDouble()),
                    onChanged: (value) {
                      controller.seek(Duration(seconds: value.toInt()));
                    },
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      controller.position.value.toString().split('.').first.text.make(),
                      controller.duration.value.toString().split('.').first.text.make(),
                    ],
                  ).pSymmetric(h: 24),
                ],
              ),
            ),
            // Controls
            FadeInUp(
              delay: const Duration(milliseconds: 400),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    onPressed: controller.playPrevious,
                    icon: const Icon(Icons.skip_previous, size: 40),
                  ),
                  CircleAvatar(
                    radius: 35,
                    backgroundColor: theme.colorScheme.primary,
                    child: IconButton(
                      icon: Icon(
                        controller.isPlaying.value ? Icons.pause : Icons.play_arrow,
                        color: Colors.white,
                        size: 40,
                      ),
                      onPressed: () {
                        if (controller.isPlaying.value) {
                          controller.pause();
                        } else {
                          controller.resume();
                        }
                      },
                    ),
                  ),
                  IconButton(
                    onPressed: controller.playNext,
                    icon: const Icon(Icons.skip_next, size: 40),
                  ),
                ],
              ).pOnly(bottom: 40),
            ),
          ],
        ),
      ),
    );
  }
}
