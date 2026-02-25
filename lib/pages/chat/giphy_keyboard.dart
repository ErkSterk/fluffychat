import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../widgets/adaptive_dialogs/adaptive_dialog_action.dart';
import '../../utils/giphy_service.dart';
class SendGifDialog extends StatefulWidget {
  final GiphyService service;
  final ValueChanged<String> onSend;

  const SendGifDialog({
    super.key,
    required this.service,
    required this.onSend,
  });

  @override
  State<SendGifDialog> createState() => _SendGifDialogState();
}

class _SendGifDialogState extends State<SendGifDialog> {
  final TextEditingController _searchController = TextEditingController();
  List<String> gifs = [];
  String? selectedGif;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadTrending();
  }

  Future<void> _loadTrending() async {
    setState(() => loading = true);
    gifs = await widget.service.trending();
    setState(() => loading = false);
  }

  Future<void> _search(String query) async {
    if (query.isEmpty) return _loadTrending();
    setState(() => loading = true);
    gifs = await widget.service.search(query);
    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog.adaptive(
      content: SizedBox(
        width: 320,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              /// Search
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextField(
                  controller: _searchController,
                  onChanged: _search,
                  decoration: const InputDecoration(
                    hintText: 'Search GIFs (e.g. Fluffy)',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
              ),

              /// GIF Grid
              SizedBox(
                height: 256,
                child: loading
                    ? const Center(
                  child: CircularProgressIndicator.adaptive(),
                )
                    : GridView.builder(
                  gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 6,
                    mainAxisSpacing: 6,
                  ),
                  itemCount: gifs.length,
                  itemBuilder: (_, i) {
                    final url = gifs[i];
                    final selected = url == selectedGif;

                    return Material(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(8),
                      clipBehavior: Clip.hardEdge,
                      child: InkWell(
                        onTap: () =>
                            setState(() => selectedGif = url),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.network(
                              url,
                              fit: BoxFit.cover,
                            ),
                            if (selected)
                              Container(
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: theme.colorScheme.primary,
                                    width: 3,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'Powered by GIPHY',
                style: theme.textTheme.labelSmall,
              ),
            ],
          ),
        ),
      ),
      actions: [
        AdaptiveDialogAction(
          onPressed: () =>
              Navigator.of(context, rootNavigator: false).pop(),
          child: const Text('Cancel'),
        ),
        AdaptiveDialogAction(
          onPressed: selectedGif == null
              ? null
              : () {
            widget.onSend(selectedGif!);
            Navigator.of(context, rootNavigator: false).pop();
          },
          child: const Text('Send'),
        ),
      ],
    );
  }
}