import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:velocity_x/velocity_x.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:animate_do/animate_do.dart';
import '../controllers/player_controller.dart';
import 'player_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    var controller = Get.put(PlayerController());

    var theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: "My Music".text.xl2.bold.color(theme.colorScheme.primary).make(),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.search))
        ],
      ),
      body: Obx(() {
        if (controller.songs.isEmpty) {
          return "No Songs Found".text.xl.makeCentered();
        }
        return ListView.builder(
          physics: const BouncingScrollPhysics(),
          itemCount: controller.songs.length,
          itemBuilder: (context, index) {
            var song = controller.songs[index];
            return FadeInUp(
              delay: Duration(milliseconds: index * 50 > 500 ? 500 : index * 50),
              child: ListTile(
                leading: QueryArtworkWidget(
                  id: song.id,
                  type: ArtworkType.AUDIO,
                  nullArtworkWidget: const Icon(Icons.music_note, size: 32),
                ).box.rounded.clip(Clip.antiAlias).make(),
                title: song.title.text.medium.maxLines(1).make(),
                subtitle: "${song.artist ?? "Unknown Artist"}".text.sm.color(Colors.grey).make(),
                onTap: () {
                  controller.playSong(song.uri, index);
                  Get.to(() => const PlayerScreen(), transition: Transition.downToUp);
                },
              ).pSymmetric(h: 12, v: 4),
            );
          },
        );
      }),
    );
  }
}
