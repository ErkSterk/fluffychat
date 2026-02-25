import 'package:fluffychat/pages/chat/giphy_keyboard.dart';
import 'package:flutter/material.dart';

import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:matrix/matrix.dart';

import 'package:fluffychat/config/themes.dart';
import 'package:fluffychat/l10n/l10n.dart';
import 'package:fluffychat/pages/chat/sticker_picker_dialog.dart';
import 'chat.dart';
import '../../utils/giphy_service.dart';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:matrix/matrix.dart';

class ChatGifPicker extends StatelessWidget {
  final ChatController controller;
  const ChatGifPicker(this.controller, {super.key});


  Future<void> sendGifAsAttachment(Room room, String gifUrl) async {
    final clientConfig = await room.client.getConfig();
    final maxUploadSize = clientConfig.mUploadSize ?? 100 * 1024 * 1024;

    final res = await http.get(Uri.parse(gifUrl));
    if (res.statusCode != 200) {
      throw Exception('Failed to download GIF');
    }

    final bytes = res.bodyBytes;

    if (bytes.length > maxUploadSize) {
      throw Exception(
          'GIF too large (${bytes.length} bytes, max $maxUploadSize)');
    }

    final file = MatrixFile(
      bytes: bytes,
      name: gifUrl.split('/').last, // use original filename
      mimeType: 'image/gif',
    );

    await room.sendFileEvent(file);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedContainer(
      duration: FluffyThemes.animationDuration,
      curve: FluffyThemes.animationCurve,
      clipBehavior: Clip.hardEdge,
      decoration: const BoxDecoration(),
      height: controller.showGifPicker
          ? MediaQuery.sizeOf(context).height / 2
          : 0,
      child: controller.showGifPicker
          ? DefaultTabController(
        length: 1,
        child: Column(
          children: [
            Expanded(
              child: TabBarView(
                children: [
                  SendGifDialog(service: GiphyService(),   onSend: (gifUrl) async {
                    try {
                      await sendGifAsAttachment(controller.room, gifUrl);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('GIF sent!')),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed to send GIF: $e')),
                      );
                    }
                  },)
                ],
              ),
            ),
          ],
        ),
      )
          : null,
    );
  }
}

class NoRecent extends StatelessWidget {
  const NoRecent({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Text(
          L10n.of(context).emoteKeyboardNoRecents,
          style: Theme.of(context).textTheme.bodyLarge,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
