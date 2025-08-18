import 'package:common/model/file_type.dart';
import 'package:localsend_app/provider/selection/selected_text_messages_provider.dart';
import 'package:refena_flutter/refena_flutter.dart';
import 'package:refena/refena.dart';
import 'package:test/test.dart';

void main() {
  group('SelectedTextMessagesProvider', () {
    late ReduxNotifierTester<List<TextMessage>> notifier;

    setUp(() {
      notifier = ReduxNotifier.test(
        redux: SelectedTextMessagesNotifier(),
      );
    });

    test('should start with empty state', () {
      expect(notifier.state, isEmpty);
    });

    group('AddTextMessageAction', () {
      test('should add a text message', () {
        const text = 'Hello World';
        notifier.redux.dispatch(AddTextMessageAction(text: text));

        expect(notifier.state.length, 1);
        expect(notifier.state.first.content, text);
        expect(notifier.state.first.crossFile.fileType, FileType.text);
        expect(notifier.state.first.crossFile.name.endsWith('.txt'), true);
      });

      test('should ignore empty text messages', () {
        notifier.redux.dispatch(AddTextMessageAction(text: '  '));

        expect(notifier.state, isEmpty);
      });

      test('should ignore duplicate content', () {
        const text = 'Hello World';
        notifier.redux.dispatch(AddTextMessageAction(text: text));
        notifier.redux.dispatch(AddTextMessageAction(text: text));

        expect(notifier.state.length, 1);
      });

      test('should add message at specific index', () {
        notifier.redux.dispatch(AddTextMessageAction(text: 'First'));
        notifier.redux.dispatch(AddTextMessageAction(text: 'Third'));
        notifier.redux.dispatch(AddTextMessageAction(text: 'Second', index: 1));

        expect(notifier.state.length, 3);
        expect(notifier.state[0].content, 'First');
        expect(notifier.state[1].content, 'Second');
        expect(notifier.state[2].content, 'Third');
      });
    });

    group('UpdateTextMessageAction', () {
      test('should update existing text message', () {
        notifier.redux.dispatch(AddTextMessageAction(text: 'Original'));
        notifier.redux.dispatch(UpdateTextMessageAction(index: 0, newText: 'Updated'));

        expect(notifier.state.length, 1);
        expect(notifier.state.first.content, 'Updated');
      });

      test('should remove message if updated to empty text', () {
        notifier.redux.dispatch(AddTextMessageAction(text: 'Original'));
        notifier.redux.dispatch(UpdateTextMessageAction(index: 0, newText: '  '));

        expect(notifier.state, isEmpty);
      });

      test('should ignore invalid index', () {
        notifier.redux.dispatch(AddTextMessageAction(text: 'Original'));
        notifier.redux.dispatch(UpdateTextMessageAction(index: 5, newText: 'Updated'));

        expect(notifier.state.length, 1);
        expect(notifier.state.first.content, 'Original');
      });

      test('should remove message if updated content is duplicate', () {
        notifier.redux.dispatch(AddTextMessageAction(text: 'First'));
        notifier.redux.dispatch(AddTextMessageAction(text: 'Second'));
        notifier.redux.dispatch(UpdateTextMessageAction(index: 1, newText: 'First'));

        expect(notifier.state.length, 1);
        expect(notifier.state.first.content, 'First');
      });
    });

    group('RemoveTextMessageAction', () {
      test('should remove message at index', () {
        notifier.redux.dispatch(AddTextMessageAction(text: 'First'));
        notifier.redux.dispatch(AddTextMessageAction(text: 'Second'));
        notifier.redux.dispatch(RemoveTextMessageAction(0));

        expect(notifier.state.length, 1);
        expect(notifier.state.first.content, 'Second');
      });

      test('should ignore invalid index', () {
        notifier.redux.dispatch(AddTextMessageAction(text: 'First'));
        notifier.redux.dispatch(RemoveTextMessageAction(5));

        expect(notifier.state.length, 1);
        expect(notifier.state.first.content, 'First');
      });
    });

    group('RemoveTextMessageByIdAction', () {
      test('should remove message by ID', () {
        notifier.redux.dispatch(AddTextMessageAction(text: 'Test'));
        final messageId = notifier.state.first.id;
        notifier.redux.dispatch(RemoveTextMessageByIdAction(messageId));

        expect(notifier.state, isEmpty);
      });

      test('should ignore non-existent ID', () {
        notifier.redux.dispatch(AddTextMessageAction(text: 'Test'));
        notifier.redux.dispatch(RemoveTextMessageByIdAction('non-existent'));

        expect(notifier.state.length, 1);
      });
    });

    group('AddMultipleTextMessagesAction', () {
      test('should add multiple unique messages', () {
        final texts = ['First', 'Second', 'Third'];
        notifier.redux.dispatch(AddMultipleTextMessagesAction(texts));

        expect(notifier.state.length, 3);
        expect(notifier.state.map((m) => m.content).toList(), texts);
      });

      test('should ignore empty and duplicate messages', () {
        final texts = ['First', '', 'First', 'Second', '  ', 'Second'];
        notifier.redux.dispatch(AddMultipleTextMessagesAction(texts));

        expect(notifier.state.length, 2);
        expect(notifier.state.map((m) => m.content).toSet(), {'First', 'Second'});
      });
    });

    group('ClearTextMessagesAction', () {
      test('should clear all messages', () {
        notifier.redux.dispatch(AddTextMessageAction(text: 'First'));
        notifier.redux.dispatch(AddTextMessageAction(text: 'Second'));
        notifier.redux.dispatch(ClearTextMessagesAction());

        expect(notifier.state, isEmpty);
      });
    });

    group('LoadTextFromArgsAction', () {
      test('should load text from --text argument', () {
        final args = ['--text', 'Hello World'];
        notifier.redux.dispatch(LoadTextFromArgsAction(args));

        expect(notifier.state.length, 1);
        expect(notifier.state.first.content, 'Hello World');
      });

      test('should load text from -t argument', () {
        final args = ['-t', 'Short text'];
        notifier.redux.dispatch(LoadTextFromArgsAction(args));

        expect(notifier.state.length, 1);
        expect(notifier.state.first.content, 'Short text');
      });

      test('should load text from --message argument', () {
        final args = ['--message', 'Test message'];
        notifier.redux.dispatch(LoadTextFromArgsAction(args));

        expect(notifier.state.length, 1);
        expect(notifier.state.first.content, 'Test message');
      });

      test('should load text from -m argument', () {
        final args = ['-m', 'Another message'];
        notifier.redux.dispatch(LoadTextFromArgsAction(args));

        expect(notifier.state.length, 1);
        expect(notifier.state.first.content, 'Another message');
      });

      test('should load multiple text messages', () {
        final args = ['--text', 'First', '-t', 'Second', '--message', 'Third'];
        notifier.redux.dispatch(LoadTextFromArgsAction(args));

        expect(notifier.state.length, 3);
        expect(notifier.state.map((m) => m.content).toList(), ['First', 'Second', 'Third']);
      });

      test('should ignore empty text arguments', () {
        final args = ['--text', '  ', '-t', 'Valid'];
        notifier.redux.dispatch(LoadTextFromArgsAction(args));

        expect(notifier.state.length, 1);
        expect(notifier.state.first.content, 'Valid');
      });
    });

    group('GetCrossFilesAction', () {
      test('should return CrossFile objects for all messages', () {
        notifier.redux.dispatch(AddTextMessageAction(text: 'First'));
        notifier.redux.dispatch(AddTextMessageAction(text: 'Second'));

        final action = GetCrossFilesAction();
        notifier.redux.dispatch(action);
        final crossFiles = action.getCrossFiles();

        expect(crossFiles.length, 2);
        expect(crossFiles.every((f) => f.fileType == FileType.text), true);
        expect(crossFiles.every((f) => f.name.endsWith('.txt')), true);
      });
    });

    group('GetTextStatsAction', () {
      test('should return correct statistics', () {
        notifier.redux.dispatch(AddTextMessageAction(text: 'Hi'));
        notifier.redux.dispatch(AddTextMessageAction(text: 'Hello World'));

        final action = GetTextStatsAction();
        notifier.redux.dispatch(action);
        final stats = action.getStats();

        expect(stats.totalMessages, 2);
        expect(stats.totalBytes, 13); // 2 + 11 bytes
        expect(stats.averageSize, 6.5);
        expect(stats.longestMessage, 'Hello World');
      });

      test('should handle empty state', () {
        final action = GetTextStatsAction();
        notifier.redux.dispatch(action);
        final stats = action.getStats();

        expect(stats.totalMessages, 0);
        expect(stats.totalBytes, 0);
        expect(stats.averageSize, 0.0);
        expect(stats.longestMessage, '');
      });
    });

    group('TextMessage', () {
      test('should create from text with correct properties', () {
        const text = 'Hello World';
        final message = TextMessage.fromText(text);

        expect(message.content, text);
        expect(message.id.isNotEmpty, true);
        expect(message.timestamp.isBefore(DateTime.now().add(Duration(seconds: 1))), true);
        expect(message.crossFile.fileType, FileType.text);
        expect(message.crossFile.name.endsWith('.txt'), true);
        expect(message.sizeInBytes, 11);
      });

      test('should detect same content correctly', () {
        final message = TextMessage.fromText('Hello World');

        expect(message.hasSameContent('Hello World'), true);
        expect(message.hasSameContent('  Hello World  '), true);
        expect(message.hasSameContent('Hello World!'), false);
      });

      test('should have equality based on ID', () {
        final message1 = TextMessage.fromText('Hello');
        final message2 = TextMessage.fromText('Hello');

        expect(message1 == message2, false); // Different IDs
        expect(message1 == message1, true); // Same instance
      });
    });
  });
}