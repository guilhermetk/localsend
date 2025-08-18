import 'package:localsend_app/provider/selection/selected_sending_files_provider.dart';
import 'package:localsend_app/provider/selection/selected_text_messages_provider.dart';
import 'package:refena_flutter/refena_flutter.dart';

/// Integration utilities for connecting SelectedTextMessagesProvider with the main sending system
class TextSenderIntegration {
  /// Transfers all text messages from SelectedTextMessagesProvider to SelectedSendingFilesProvider
  /// This allows text messages to be sent alongside files using the existing infrastructure
  static void transferTextToSendingFiles(Ref ref) {
    final textMessages = ref.read(selectedTextMessagesProvider);
    
    if (textMessages.isEmpty) {
      return;
    }

    // Add each text message as a CrossFile to the sending files
    for (final textMessage in textMessages) {
      ref.redux(selectedSendingFilesProvider).dispatch(
        AddBinaryAction(
          bytes: textMessage.crossFile.bytes!,
          fileType: textMessage.crossFile.fileType,
          fileName: textMessage.crossFile.name,
        ),
      );
    }
  }

  /// Loads text from command line arguments and adds them to both providers
  /// This ensures text from CLI is available in both the text sender and main sending system
  static void loadTextFromArgs(Ref ref, List<String> args) {
    // Load text into the dedicated text sender provider
    ref.redux(selectedTextMessagesProvider).dispatch(LoadTextFromArgsAction(args));
    
    // Also load directly into the main sending files provider for immediate sending
    ref.redux(selectedSendingFilesProvider).dispatch(LoadSelectionFromArgsAction(args));
  }

  /// Adds a text message to both providers for consistency
  static void addTextMessage(Ref ref, String text) {
    // Add to text sender provider
    ref.redux(selectedTextMessagesProvider).dispatch(AddTextMessageAction(text: text));
    
    // Add to main sending files provider
    ref.redux(selectedSendingFilesProvider).dispatch(AddMessageAction(message: text));
  }

  /// Clears text messages from both providers
  static void clearAllText(Ref ref) {
    ref.redux(selectedTextMessagesProvider).dispatch(ClearTextMessagesAction());
    // Note: We don't clear the main sending files provider as it may contain files too
  }

  /// Gets the combined count of text messages from both providers
  static int getTotalTextMessageCount(Ref ref) {
    final textSenderCount = ref.read(selectedTextMessagesProvider).length;
    final sendingFilesTextCount = ref.read(selectedSendingFilesProvider)
        .where((file) => file.fileType.name == 'text')
        .length;
    
    return textSenderCount + sendingFilesTextCount;
  }

  /// Checks if there are any text messages ready to send
  static bool hasTextMessages(Ref ref) {
    return ref.read(selectedTextMessagesProvider).isNotEmpty ||
           ref.read(selectedSendingFilesProvider)
               .any((file) => file.fileType.name == 'text');
  }

  /// Gets statistics about all text content across both providers
  static Map<String, dynamic> getTextStatistics(Ref ref) {
    final textMessages = ref.read(selectedTextMessagesProvider);
    final sendingFiles = ref.read(selectedSendingFilesProvider);
    
    final textSenderStats = ref.redux(selectedTextMessagesProvider)
        .dispatch(GetTextStatsAction())
        .getStats();
    
    final sendingFilesTextCount = sendingFiles
        .where((file) => file.fileType.name == 'text')
        .length;
    
    final sendingFilesTextBytes = sendingFiles
        .where((file) => file.fileType.name == 'text')
        .fold<int>(0, (sum, file) => sum + file.size);
    
    return {
      'textSender': {
        'count': textSenderStats.totalMessages,
        'bytes': textSenderStats.totalBytes,
        'averageSize': textSenderStats.averageSize,
      },
      'sendingFiles': {
        'textCount': sendingFilesTextCount,
        'textBytes': sendingFilesTextBytes,
      },
      'total': {
        'count': textSenderStats.totalMessages + sendingFilesTextCount,
        'bytes': textSenderStats.totalBytes + sendingFilesTextBytes,
      },
    };
  }
}

/// Extension methods for easier text handling in widgets
extension TextSenderRef on Ref {
  /// Quick access to add a text message
  void addText(String text) {
    TextSenderIntegration.addTextMessage(this, text);
  }

  /// Quick access to clear all text
  void clearText() {
    TextSenderIntegration.clearAllText(this);
  }

  /// Quick access to check if text messages exist
  bool get hasText => TextSenderIntegration.hasTextMessages(this);

  /// Quick access to get text message count
  int get textCount => TextSenderIntegration.getTotalTextMessageCount(this);

  /// Quick access to transfer text to sending files
  void transferTextToFiles() {
    TextSenderIntegration.transferTextToSendingFiles(this);
  }
}

/// Widget mixin for components that need text sending functionality
mixin TextSenderMixin {
  /// Adds a text message using the provided ref
  void addTextMessage(Ref ref, String text) {
    TextSenderIntegration.addTextMessage(ref, text);
  }

  /// Transfers text messages to the main sending system
  void prepareTextForSending(Ref ref) {
    TextSenderIntegration.transferTextToSendingFiles(ref);
  }

  /// Gets text statistics for display in UI
  Map<String, dynamic> getTextStats(Ref ref) {
    return TextSenderIntegration.getTextStatistics(ref);
  }
}