import 'package:flutter/material.dart';

class TenantChatScreen extends StatefulWidget {
  final String ownerName;
  final String propertyName;

  const TenantChatScreen({
    super.key,
    required this.ownerName,
    required this.propertyName,
  });

  @override
  State<TenantChatScreen> createState() =>
      _TenantChatScreenState();
}

class _TenantChatScreenState extends State<TenantChatScreen> {

  final TextEditingController messageController =
      TextEditingController();

  final List<Map<String, dynamic>> messages = [
    {
      "message": "Hello, is this property available?",
      "isMe": true,
      "time": "10:20 PM",
      "seen": true,
    },

    {
      "message": "Yes, the room is available.",
      "isMe": false,
      "time": "10:22 PM",
      "seen": true,
    },

    {
      "message": "Can I visit the property tomorrow?",
      "isMe": true,
      "time": "10:25 PM",
      "seen": true,
    },

    {
      "message": "Yes, you can visit tomorrow.",
      "isMe": false,
      "time": "10:30 PM",
      "seen": true,
    },
  ];

  void sendMessage() {

    String message =
        messageController.text.trim();

    if (message.isEmpty) {
      return;
    }

    setState(() {

      messages.add({
        "message": message,
        "isMe": true,
        "time": "Now",
        "seen": true,
      });

    });

    messageController.clear();
  }

  @override
  void dispose() {

    messageController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor:
          const Color(0xFFF8FAF8),

      appBar: AppBar(

        backgroundColor:
            const Color(0xFF2E7D32),

        foregroundColor:
            Colors.white,

        title: Column(

          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [

            Text(
              widget.ownerName,

              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            Text(
              widget.propertyName,

              style: const TextStyle(
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),

      body: Column(

        children: [

          Expanded(

            child: ListView.builder(

              padding:
                  const EdgeInsets.all(16),

              itemCount:
                  messages.length,

              itemBuilder:
                  (context, index) {

                final item =
                    messages[index];

                bool isMe =
                    item["isMe"];

                return Align(

                  alignment: isMe
                      ? Alignment.centerRight
                      : Alignment.centerLeft,

                  child: Container(

                    margin:
                        const EdgeInsets.only(
                      bottom: 10,
                    ),

                    padding:
                        const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),

                    constraints:
                        BoxConstraints(
                      maxWidth:
                          MediaQuery.of(context)
                                  .size
                                  .width *
                              0.75,
                    ),

                    decoration:
                        BoxDecoration(

                      color: isMe
                          ? const Color(
                              0xFF2E7D32)
                          : Colors.white,

                      borderRadius:
                          BorderRadius.circular(
                        16,
                      ),

                      boxShadow: [

                        BoxShadow(
                          blurRadius: 3,
                          color: Colors.black
                              .withOpacity(
                            0.05,
                          ),
                        ),
                      ],
                    ),

                    child: Column(

                      crossAxisAlignment:
                          CrossAxisAlignment.end,

                      children: [

                        Align(

                          alignment:
                              Alignment.centerLeft,

                          child: Text(

                            item["message"],

                            style: TextStyle(

                              color: isMe
                                  ? Colors.white
                                  : Colors.black87,

                              fontSize: 15,
                            ),
                          ),
                        ),

                        const SizedBox(
                          height: 5,
                        ),

                        Row(

                          mainAxisSize:
                              MainAxisSize.min,

                          children: [

                            Text(

                              item["time"],

                              style: TextStyle(

                                color: isMe
                                    ? Colors.white70
                                    : Colors.grey,

                                fontSize: 10,
                              ),
                            ),

                            if (isMe) ...[

                              const SizedBox(
                                width: 5,
                              ),

                              Icon(

                                item["seen"]
                                    ? Icons.done_all
                                    : Icons.done,

                                size: 16,

                                color: item["seen"]
                                    ? Colors
                                        .lightBlueAccent
                                    : Colors.white70,
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          Container(

            padding:
                const EdgeInsets.all(10),

            color: Colors.white,

            child: Row(

              children: [

                Expanded(

                  child: TextField(

                    controller:
                        messageController,

                    textInputAction:
                        TextInputAction.send,

                    onSubmitted:
                        (_) => sendMessage(),

                    decoration:
                        InputDecoration(

                      hintText:
                          "Type a message...",

                      filled: true,

                      fillColor:
                          const Color(
                              0xFFF1F5F1),

                      border:
                          OutlineInputBorder(

                        borderRadius:
                            BorderRadius.circular(
                          25,
                        ),

                        borderSide:
                            BorderSide.none,
                      ),

                      contentPadding:
                          const EdgeInsets
                              .symmetric(
                        horizontal: 18,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),

                const SizedBox(
                  width: 8,
                ),

                FloatingActionButton(

                  mini: true,

                  backgroundColor:
                      const Color(
                          0xFF2E7D32),

                  onPressed:
                      sendMessage,

                  child: const Icon(
                    Icons.send,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}