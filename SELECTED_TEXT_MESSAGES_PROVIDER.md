# Selected Text Messages Provider

A dedicated provider for managing selected text messages in LocalSend, built using the same patterns as the `selected_sending_files_provider.dart`.

## Overview

The Selected Text Messages Provider is a specialized state management solution for handling text messages that will be sent to other devices. It provides a clean separation between text message management and file management while maintaining compatibility with the existing sending infrastructure.

## Key Features

- **Dedicated text message handling** with proper UTF-8 encoding
- **Duplicate detection** to prevent sending the same message multiple times
- **Command-line argument processing** for `--text`, `-t`, `--message`, `-m` flags
- **CrossFile conversion** for seamless integration with existing sending system
- **Statistics and analytics** for text message insights
- **Memory-efficient** text storage and processing

## Architecture

### Core Components

#### `TextMessage` Class
Represents a single text message with metadata:
```dart
class TextMessage {
  final String id;           // Unique identifier
  final String content;      // The actual text content
  final DateTime timestamp;  // When the message was created
  final CrossFile crossFile; // Converted file representation
}
```

#### `SelectedTextMessagesNotifier`
Redux-based state manager that maintains a list of `TextMessage` objects.

### Actions

#### Adding Text Messages
- `AddTextMessageAction` - Adds a single text message
- `AddMultipleTextMessagesAction` - Adds multiple messages at once
- `LoadTextFromArgsAction` - Loads text from command-line arguments

#### Modifying Text Messages
- `UpdateTextMessageAction` - Updates existing message content
- `RemoveTextMessageAction` - Removes message by index
- `RemoveTextMessageByIdAction` - Removes message by ID

#### Utility Actions
- `ClearTextMessagesAction` - Removes all text messages
- `GetCrossFilesAction` - Converts all messages to CrossFile objects
- `GetTextStatsAction` - Provides statistics about text messages

## Usage Examples

### Basic Text Message Management

```dart
// Add a text message
ref.redux(selectedTextMessagesProvider).dispatch(
  AddTextMessageAction(text: "Hello World")
);

// Update an existing message
ref.redux(selectedTextMessagesProvider).dispatch(
  UpdateTextMessageAction(index: 0, newText: "Hello Universe")
);

// Remove a message
ref.redux(selectedTextMessagesProvider).dispatch(
  RemoveTextMessageAction(0)
);

// Clear all messages
ref.redux(selectedTextMessagesProvider).dispatch(
  ClearTextMessagesAction()
);
```

### Command-Line Integration

```dart
// Load text from command-line arguments
final args = ['--text', 'Hello', '-t', 'World', '--message', 'Test'];
ref.redux(selectedTextMessagesProvider).dispatch(
  LoadTextFromArgsAction(args)
);
```

### Integration with Sending System

```dart
// Get CrossFile objects for sending
final action = GetCrossFilesAction();
ref.redux(selectedTextMessagesProvider).dispatch(action);
final crossFiles = action.getCrossFiles();

// Transfer to main sending system
TextSenderIntegration.transferTextToSendingFiles(ref);
```

### Statistics and Analytics

```dart
// Get text statistics
final action = GetTextStatsAction();
ref.redux(selectedTextMessagesProvider).dispatch(action);
final stats = action.getStats();

print('Total messages: ${stats.totalMessages}');
print('Total bytes: ${stats.totalBytes}');
print('Average size: ${stats.averageSize}');
print('Longest message: ${stats.longestMessage}');
```

## Integration Utilities

The `TextSenderIntegration` class provides helper methods for connecting the text sender with the main sending system:

### Key Methods

- `transferTextToSendingFiles(ref)` - Moves text messages to main sending queue
- `loadTextFromArgs(ref, args)` - Loads text from CLI arguments
- `addTextMessage(ref, text)` - Adds text to both providers
- `hasTextMessages(ref)` - Checks if any text messages exist
- `getTextStatistics(ref)` - Gets comprehensive text statistics

### Extension Methods

```dart
// Using extension methods for cleaner syntax
ref.addText("Hello World");           // Add text message
ref.clearText();                      // Clear all text
final hasText = ref.hasText;          // Check if text exists
final count = ref.textCount;          // Get text message count
ref.transferTextToFiles();            // Transfer to sending system
```

## Widget Integration

Use the `TextSenderMixin` for components that need text functionality:

```dart
class MyWidget extends ConsumerWidget with TextSenderMixin {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ElevatedButton(
      onPressed: () {
        addTextMessage(ref, "Button clicked!");
        prepareTextForSending(ref);
      },
      child: Text('Send Text'),
    );
  }
}
```

## Features

### Duplicate Detection
The provider automatically detects and prevents duplicate text messages:
```dart
ref.addText("Hello");
ref.addText("Hello"); // This will be ignored
```

### Memory Efficiency
- Text is converted to bytes only when needed
- CrossFile objects are created on-demand
- Minimal memory footprint for large text collections

### UTF-8 Encoding
All text is properly encoded as UTF-8 bytes, ensuring compatibility with the existing LocalSend file transfer system.

### Command-Line Support
Supports all text-related CLI flags:
- `--text "message"` or `-t "message"`
- `--message "message"` or `-m "message"`

## Error Handling

The provider includes comprehensive error handling:
- Invalid indices are safely ignored
- Empty or whitespace-only text is rejected
- Non-existent message IDs are handled gracefully
- Logging provides detailed information about operations

## Testing

Comprehensive test suite covers:
- All action types and edge cases
- Duplicate detection logic
- Command-line argument parsing
- CrossFile conversion accuracy
- Statistics calculation correctness

Run tests with:
```bash
flutter test test/unit/provider/selected_text_messages_provider_test.dart
```

## Performance Considerations

- **O(1)** message addition and removal by index
- **O(n)** duplicate detection (where n = number of messages)
- **O(n)** statistics calculation
- Memory usage scales linearly with content size
- Efficient UTF-8 encoding/decoding

## Future Enhancements

Potential improvements:
- Rich text formatting support
- Message templates and shortcuts
- Text compression for large messages
- Batch operations for better performance
- Message priority and scheduling
- Text encryption for sensitive content

## Compatibility

This provider is designed to work seamlessly with:
- Existing `selected_sending_files_provider.dart`
- Current CLI argument processing
- LocalSend's CrossFile system
- Redux state management architecture
- All supported platforms (Android, iOS, Windows, macOS, Linux)