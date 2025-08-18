import 'dart:convert' show utf8;
import 'dart:typed_data';

import 'package:common/model/file_type.dart';
import 'package:localsend_app/model/cross_file.dart';
import 'package:logging/logging.dart';
import 'package:refena_flutter/refena_flutter.dart';
import 'package:uuid/uuid.dart';

final _logger = Logger('SelectedTextMessages');
const _uuid = Uuid();

/// Manages text messages selected for sending.
/// This provider specifically handles text content that will be sent to other devices.
final selectedTextMessagesProvider = ReduxProvider<SelectedTextMessagesNotifier, List<TextMessage>>((ref) {
  return SelectedTextMessagesNotifier();
});

class SelectedTextMessagesNotifier extends ReduxNotifier<List<TextMessage>> {
  @override
  List<TextMessage> init() => [];
}

/// Represents a text message ready to be sent
class TextMessage {
  final String id;
  final String content;
  final DateTime timestamp;
  final CrossFile crossFile;

  TextMessage({
    required this.id,
    required this.content,
    required this.timestamp,
    required this.crossFile,
  });

  /// Creates a TextMessage from raw text content
  factory TextMessage.fromText(String text) {
    final id = _uuid.v4();
    final timestamp = DateTime.now().toUtc();
    final bytes = utf8.encode(text);
    
    final crossFile = CrossFile(
      name: '$id.txt',
      fileType: FileType.text,
      size: bytes.length,
      thumbnail: null,
      asset: null,
      path: null,
      bytes: bytes,
      lastModified: timestamp,
      lastAccessed: timestamp,
    );

    return TextMessage(
      id: id,
      content: text,
      timestamp: timestamp,
      crossFile: crossFile,
    );
  }

  /// Gets the size of the text message in bytes
  int get sizeInBytes => utf8.encode(content).length;

  /// Checks if this message has the same content as another
  bool hasSameContent(String otherText) {
    return content.trim() == otherText.trim();
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TextMessage && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

/// Adds a new text message to the queue
class AddTextMessageAction extends ReduxAction<SelectedTextMessagesNotifier, List<TextMessage>> {
  final String text;
  final int? index;

  AddTextMessageAction({
    required this.text,
    this.index,
  });

  @override
  List<TextMessage> reduce() {
    if (text.trim().isEmpty) {
      _logger.info('Ignoring empty text message');
      return state;
    }

    // Check for duplicate content
    final trimmedText = text.trim();
    if (state.any((msg) => msg.hasSameContent(trimmedText))) {
      _logger.info('Ignoring duplicate text message');
      return state;
    }

    final textMessage = TextMessage.fromText(trimmedText);
    _logger.info('Adding text message: ${textMessage.id} (${textMessage.sizeInBytes} bytes)');

    final newState = List<TextMessage>.from(state);
    if (index != null && index! >= 0 && index! <= newState.length) {
      newState.insert(index!, textMessage);
    } else {
      newState.add(textMessage);
    }

    return List.unmodifiable(newState);
  }
}

/// Updates an existing text message
class UpdateTextMessageAction extends ReduxAction<SelectedTextMessagesNotifier, List<TextMessage>> {
  final int index;
  final String newText;

  UpdateTextMessageAction({
    required this.index,
    required this.newText,
  });

  @override
  List<TextMessage> reduce() {
    if (index < 0 || index >= state.length) {
      _logger.warning('Invalid index for updating text message: $index');
      return state;
    }

    if (newText.trim().isEmpty) {
      _logger.info('Removing text message due to empty content');
      return List.unmodifiable(List<TextMessage>.from(state)..removeAt(index));
    }

    final trimmedText = newText.trim();
    final oldMessage = state[index];

    // Check if content actually changed
    if (oldMessage.hasSameContent(trimmedText)) {
      _logger.info('Text content unchanged, skipping update');
      return state;
    }

    // Check for duplicate content with other messages
    final hasDuplicate = state.asMap().entries.any((entry) => 
      entry.key != index && entry.value.hasSameContent(trimmedText)
    );

    if (hasDuplicate) {
      _logger.info('Duplicate content detected, removing original message');
      return List.unmodifiable(List<TextMessage>.from(state)..removeAt(index));
    }

    final updatedMessage = TextMessage.fromText(trimmedText);
    _logger.info('Updating text message at index $index: ${updatedMessage.id}');

    final newState = List<TextMessage>.from(state);
    newState[index] = updatedMessage;

    return List.unmodifiable(newState);
  }
}

/// Removes a text message at the specified index
class RemoveTextMessageAction extends ReduxAction<SelectedTextMessagesNotifier, List<TextMessage>> {
  final int index;

  RemoveTextMessageAction(this.index);

  @override
  List<TextMessage> reduce() {
    if (index < 0 || index >= state.length) {
      _logger.warning('Invalid index for removing text message: $index');
      return state;
    }

    final messageId = state[index].id;
    _logger.info('Removing text message: $messageId');

    return List.unmodifiable(List<TextMessage>.from(state)..removeAt(index));
  }
}

/// Removes a text message by its ID
class RemoveTextMessageByIdAction extends ReduxAction<SelectedTextMessagesNotifier, List<TextMessage>> {
  final String messageId;

  RemoveTextMessageByIdAction(this.messageId);

  @override
  List<TextMessage> reduce() {
    final index = state.indexWhere((msg) => msg.id == messageId);
    if (index == -1) {
      _logger.warning('Text message not found: $messageId');
      return state;
    }

    _logger.info('Removing text message by ID: $messageId');
    return List.unmodifiable(List<TextMessage>.from(state)..removeAt(index));
  }
}

/// Adds multiple text messages from a list of strings
class AddMultipleTextMessagesAction extends ReduxAction<SelectedTextMessagesNotifier, List<TextMessage>> {
  final List<String> texts;

  AddMultipleTextMessagesAction(this.texts);

  @override
  List<TextMessage> reduce() {
    final newMessages = <TextMessage>[];
    final existingContents = state.map((msg) => msg.content.trim()).toSet();

    for (final text in texts) {
      final trimmedText = text.trim();
      if (trimmedText.isNotEmpty && !existingContents.contains(trimmedText)) {
        final textMessage = TextMessage.fromText(trimmedText);
        newMessages.add(textMessage);
        existingContents.add(trimmedText);
        _logger.info('Adding text message: ${textMessage.id}');
      }
    }

    if (newMessages.isEmpty) {
      _logger.info('No new text messages to add');
      return state;
    }

    _logger.info('Added ${newMessages.length} text messages');
    return List.unmodifiable([...state, ...newMessages]);
  }
}

/// Clears all text messages
class ClearTextMessagesAction extends ReduxAction<SelectedTextMessagesNotifier, List<TextMessage>> {
  @override
  List<TextMessage> reduce() {
    _logger.info('Clearing all text messages (${state.length} messages)');
    return const [];
  }
}

/// Loads text messages from command line arguments
class LoadTextFromArgsAction extends ReduxAction<SelectedTextMessagesNotifier, List<TextMessage>> {
  final List<String> args;

  LoadTextFromArgsAction(this.args);

  @override
  List<TextMessage> reduce() {
    final textMessages = <String>[];
    bool nextText = false;

    for (final arg in args) {
      if (arg == '--text' || arg == '-t' || arg == '--message' || arg == '-m') {
        nextText = true;
        continue;
      }

      if (nextText) {
        nextText = false;
        if (arg.trim().isNotEmpty) {
          textMessages.add(arg.trim());
        }
        continue;
      }
    }

    if (textMessages.isEmpty) {
      return state;
    }

    _logger.info('Loading ${textMessages.length} text messages from arguments');
    return dispatch(AddMultipleTextMessagesAction(textMessages));
  }
}

/// Converts all text messages to CrossFile objects for sending
class GetCrossFilesAction extends ReduxAction<SelectedTextMessagesNotifier, List<TextMessage>> {
  @override
  List<TextMessage> reduce() {
    return state;
  }

  /// Gets all text messages as CrossFile objects
  List<CrossFile> getCrossFiles() {
    return state.map((textMessage) => textMessage.crossFile).toList();
  }
}

/// Gets statistics about the current text messages
class GetTextStatsAction extends ReduxAction<SelectedTextMessagesNotifier, List<TextMessage>> {
  @override
  List<TextMessage> reduce() {
    return state;
  }

  /// Gets statistics about the text messages
  TextStats getStats() {
    final totalMessages = state.length;
    final totalBytes = state.fold<int>(0, (sum, msg) => sum + msg.sizeInBytes);
    final averageSize = totalMessages > 0 ? totalBytes / totalMessages : 0.0;
    final longestMessage = state.fold<String>('', (longest, msg) => 
      msg.content.length > longest.length ? msg.content : longest
    );

    return TextStats(
      totalMessages: totalMessages,
      totalBytes: totalBytes,
      averageSize: averageSize,
      longestMessage: longestMessage,
    );
  }
}

/// Statistics about text messages
class TextStats {
  final int totalMessages;
  final int totalBytes;
  final double averageSize;
  final String longestMessage;

  TextStats({
    required this.totalMessages,
    required this.totalBytes,
    required this.averageSize,
    required this.longestMessage,
  });

  @override
  String toString() {
    return 'TextStats(messages: $totalMessages, bytes: $totalBytes, avg: ${averageSize.toStringAsFixed(1)})';
  }
}