import 'package:common/model/file_type.dart';
import 'package:localsend_app/provider/selection/selected_sending_files_provider.dart';
import 'package:refena_flutter/refena_flutter.dart';
import 'package:test/test.dart';

void main() {
  group('LoadSelectionFromArgsAction', () {
    test('Should handle --text argument and add message', () async {
      final notifier = ReduxNotifier.test(
        redux: SelectedSendingFilesNotifier(),
      );

      expect(notifier.state, []);

      final action = LoadSelectionFromArgsAction(['--text', 'Hello World']);
      final (newState, filesAdded) = await notifier.redux.dispatchAsyncTakeResult(action);

      expect(filesAdded, true);
      expect(newState.length, 1);
      expect(newState.first.fileType, FileType.text);
      expect(newState.first.name.endsWith('.txt'), true);
      expect(String.fromCharCodes(newState.first.bytes!), 'Hello World');
    });

    test('Should handle -t argument and add message', () async {
      final notifier = ReduxNotifier.test(
        redux: SelectedSendingFilesNotifier(),
      );

      expect(notifier.state, []);

      final action = LoadSelectionFromArgsAction(['-t', 'Short text']);
      final (newState, filesAdded) = await notifier.redux.dispatchAsyncTakeResult(action);

      expect(filesAdded, true);
      expect(newState.length, 1);
      expect(newState.first.fileType, FileType.text);
      expect(String.fromCharCodes(newState.first.bytes!), 'Short text');
    });

    test('Should handle --message argument and add message', () async {
      final notifier = ReduxNotifier.test(
        redux: SelectedSendingFilesNotifier(),
      );

      expect(notifier.state, []);

      final action = LoadSelectionFromArgsAction(['--message', 'Test message']);
      final (newState, filesAdded) = await notifier.redux.dispatchAsyncTakeResult(action);

      expect(filesAdded, true);
      expect(newState.length, 1);
      expect(newState.first.fileType, FileType.text);
      expect(String.fromCharCodes(newState.first.bytes!), 'Test message');
    });

    test('Should handle -m argument and add message', () async {
      final notifier = ReduxNotifier.test(
        redux: SelectedSendingFilesNotifier(),
      );

      expect(notifier.state, []);

      final action = LoadSelectionFromArgsAction(['-m', 'Another message']);
      final (newState, filesAdded) = await notifier.redux.dispatchAsyncTakeResult(action);

      expect(filesAdded, true);
      expect(newState.length, 1);
      expect(newState.first.fileType, FileType.text);
      expect(String.fromCharCodes(newState.first.bytes!), 'Another message');
    });

    test('Should ignore empty text messages', () async {
      final notifier = ReduxNotifier.test(
        redux: SelectedSendingFilesNotifier(),
      );

      expect(notifier.state, []);

      final action = LoadSelectionFromArgsAction(['--text', '  ']);
      final (newState, filesAdded) = await notifier.redux.dispatchAsyncTakeResult(action);

      expect(filesAdded, false);
      expect(newState.length, 0);
    });

    test('Should handle multiple text arguments', () async {
      final notifier = ReduxNotifier.test(
        redux: SelectedSendingFilesNotifier(),
      );

      expect(notifier.state, []);

      final action = LoadSelectionFromArgsAction(['--text', 'First message', '-t', 'Second message']);
      final (newState, filesAdded) = await notifier.redux.dispatchAsyncTakeResult(action);

      expect(filesAdded, true);
      expect(newState.length, 2);
      expect(String.fromCharCodes(newState.first.bytes!), 'First message');
      expect(String.fromCharCodes(newState.last.bytes!), 'Second message');
    });
  });
}