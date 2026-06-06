import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import '../../models/ticket.dart';
import '../../models/comment.dart';
import '../../providers/chat_provider.dart';
import '../../providers/auth_provider.dart';

class ChatRoomScreen extends StatefulWidget {
  final Ticket ticket;
  const ChatRoomScreen({super.key, required this.ticket});

  @override
  State<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  late final TextEditingController _textController;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController();
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _handleAttachmentSelection(ChatProvider chatProvider, dynamic currentUser) async {
    if (currentUser == null) return;

    final FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'mp4', 'mov', 'pdf'],
    );

    if (result != null && result.files.single.path != null) {
      final File file = File(result.files.single.path!);
      final String fileName = result.files.single.name;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Subiendo evidencia: $fileName...'), duration: const Duration(seconds: 2)),
      );

      final String? fileUrl = await chatProvider.uploadChatAttachment(widget.ticket.id, file, fileName);

      if (fileUrl != null) {
        await chatProvider.sendMessage(
          ticketId: widget.ticket.id,
          user: currentUser,
          message: 'Envió un archivo adjunto: $fileName',
          attachmentUrls: [fileUrl],
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error al intentar subir el archivo.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final chatProvider = Provider.of<ChatProvider>(context);
    final user = Provider.of<AuthProvider>(context).currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Chat de Soporte Técnico", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
            Text("Ticket #REQ-2026-${widget.ticket.serialNumber.toString().padLeft(3, '0')}", style: const TextStyle(fontSize: 12, color: Colors.white70)),
          ],
        ),
        backgroundColor: const Color(0xFF0F3A5F), // Tono institucional unificado
        foregroundColor: Colors.white,
        elevation: 1,
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<Comment>>(
              stream: chatProvider.getMessageStream(widget.ticket.id),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text("Error al cargar la conversación: ${snapshot.error}"));
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.chat_bubble_outline, size: 54, color: Colors.grey.shade400),
                        const SizedBox(height: 12),
                        Text("No hay mensajes previos.", style: TextStyle(color: Colors.grey.shade500, fontWeight: FontWeight.w500)),
                        Text("Escribe un mensaje para iniciar el soporte en tiempo real.", style: TextStyle(color: Colors.grey.shade400, fontSize: 13)),
                      ],
                    ),
                  );
                }

                final messages = snapshot.data!;

                return ListView.builder(
                  controller: _scrollController,
                  reverse: true, 
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  itemCount: messages.length,
                  itemBuilder: (context, i) {
                    final msg = messages[i];
                    // El secreto de la bidireccionalidad: Compara las IDs
                    final isMe = msg.userId == user?.id;

                    final String displayName = isMe ? "Tú" : msg.userName;
                    final String roleLabel = msg.userRole.toUpperCase();

                    return Align(
                      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
                        child: Column(
                          crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(left: 6, right: 6, bottom: 3),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    displayName,
                                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isMe ? const Color(0xFF0F3A5F) : Colors.black87),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    "• $roleLabel",
                                    style: TextStyle(
                                      fontSize: 9, 
                                      fontWeight: FontWeight.w600, 
                                      color: msg.userRole.toLowerCase() == 'alumno' 
                                          ? Colors.orange.shade800 
                                          : const Color(0xFF3B82F6),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isMe ? const Color(0xFF0F3A5F) : Colors.white,
                                borderRadius: BorderRadius.only(
                                  topLeft: const Radius.circular(16),
                                  topRight: const Radius.circular(16),
                                  bottomLeft: isMe ? const Radius.circular(16) : const Radius.circular(2),
                                  bottomRight: isMe ? const Radius.circular(2) : const Radius.circular(16),
                                ),
                                boxShadow: [
                                  BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 6, offset: const Offset(0, 3))
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    msg.message,
                                    style: TextStyle(color: isMe ? Colors.white : const Color(0xFF1E293B), fontSize: 14.5, height: 1.3),
                                  ),
                                  if (msg.attachments.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    ...msg.attachments.map((url) => _buildAttachmentView(url, isMe)),
                                  ]
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(top: 3, left: 6, right: 6),
                              child: Text(
                                DateFormat("hh:mm a").format(msg.createdAt),
                                style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          if (chatProvider.isUploading)
            const LinearProgressIndicator(backgroundColor: Color(0xFFE2E8F0), color: Color(0xFF0F3A5F)),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, -2))]
            ),
            child: SafeArea(
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline, color: Color(0xFF475569), size: 26),
                    onPressed: () => _handleAttachmentSelection(chatProvider, user),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _textController,
                      textCapitalization: TextCapitalization.sentences,
                      maxLines: null,
                      decoration: InputDecoration(
                        hintText: 'Responder al alumno...',
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        filled: true,
                        fillColor: const Color(0xFFF1F5F9),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  CircleAvatar(
                    backgroundColor: const Color(0xFF0F3A5F),
                    radius: 21,
                    child: IconButton(
                      icon: const Icon(Icons.send, color: Colors.white, size: 18),
                      onPressed: () async {
                        final text = _textController.text.trim();
                        if (text.isNotEmpty && user != null) {
                          _textController.clear();
                          await chatProvider.sendMessage(
                            ticketId: widget.ticket.id,
                            user: user,
                            message: text,
                          );
                        }
                      },
                    ),
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildAttachmentView(String url, bool isMe) {
    final String cleanUrl = url.toLowerCase().split('?').first;
    
    if (cleanUrl.endsWith('.jpg') || cleanUrl.endsWith('.jpeg') || cleanUrl.endsWith('.png')) {
      return Padding(
        padding: const EdgeInsets.only(top: 4),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            url,
            height: 160,
            width: double.infinity,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Container(
                height: 160,
                color: Colors.black12,
                child: const Center(child: CircularProgressIndicator()),
              );
            },
          ),
        ),
      );
    }
    
    if (cleanUrl.endsWith('.mp4') || cleanUrl.endsWith('.mov')) {
      return Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: isMe ? Colors.white24 : Colors.grey.shade100, borderRadius: BorderRadius.circular(8)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.video_library, color: isMe ? Colors.white : const Color(0xFF0F3A5F)),
            const SizedBox(width: 8),
            Text("Evidencia_Video.mp4", style: TextStyle(fontSize: 12, color: isMe ? Colors.white : Colors.black87, fontWeight: FontWeight.w500)),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: isMe ? Colors.white24 : Colors.grey.shade100, borderRadius: BorderRadius.circular(8)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.picture_as_pdf, color: isMe ? Colors.white : Colors.red.shade700),
          const SizedBox(width: 8),
          Text("Documentación.pdf", style: TextStyle(fontSize: 12, color: isMe ? Colors.white : Colors.black87, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}