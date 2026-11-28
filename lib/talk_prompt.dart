import 'package:material_ui/material_ui.dart';

Future<String?> askKittyPrompt(BuildContext context) {
  var message = '';
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheet) {
      void send(String text) {
        if (text.trim().isNotEmpty) Navigator.of(sheet).pop(text);
      }

      return Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheet).bottom),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Talk to Kitty',
                  style: Theme.of(sheet).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextField(
                        autofocus: true,
                        maxLength: 120,
                        textInputAction: TextInputAction.send,
                        decoration: const InputDecoration(
                          labelText: 'Type a message',
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (text) => message = text,
                        onSubmitted: send,
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      tooltip: 'Send to Kitty',
                      icon: const Icon(Icons.send_rounded),
                      onPressed: () => send(message),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final prompt in [
                      'Tell me a joke',
                      'I feel tired',
                      'Tell me a story',
                    ])
                      ActionChip(
                        label: Text(prompt),
                        onPressed: () => send(prompt),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
