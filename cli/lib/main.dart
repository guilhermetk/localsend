import 'dart:convert';
import 'dart:io';

import 'package:args/args.dart';
import 'package:path/path.dart' as path;

Future<void> main(List<String> arguments) async {
  final parser = ArgParser();

  parser.addFlag('help', abbr: 'h', negatable: false, help: 'Prints usage information', defaultsTo: false);
  parser.addFlag('receive', abbr: 'r', negatable: false, help: 'Start a server to receive files', defaultsTo: false);
  parser.addFlag('send', abbr: 's', negatable: false, help: 'Setups a client to send files', defaultsTo: false);
  parser.addOption('text', abbr: 't', help: 'Send text message');
  parser.addOption('message', abbr: 'm', help: 'Send text message (alias for --text)');

  final results = parser.parse(arguments);

  if (results['help']) {
    _printUsage(parser);
    return;
  }

  final receive = results['receive'] as bool;
  final send = results['send'] as bool;
  final text = results['text'] as String?;
  final message = results['message'] as String?;
  final textToSend = text ?? message;

  if (receive) {
    print('Starting server...');
  } else if (send || textToSend != null) {
    if (textToSend != null) {
      await _sendText(textToSend, arguments);
    } else {
      print('Setting up client...');
    }
  } else {
    _printUsage(parser);
  }
}

Future<void> _sendText(String text, List<String> arguments) async {
  print('Sending text message: "${text.length > 50 ? '${text.substring(0, 50)}...' : text}"');
  
  // Launch the main LocalSend app with the text as an argument
  // We'll use the existing main app infrastructure by passing --text argument
  final executablePath = Platform.resolvedExecutable;
  final appPath = executablePath.replaceAll(RegExp(r'[/\\]cli[/\\]'), '/app/');
  
  try {
    final process = await Process.start(
      appPath,
      ['--text', text],
      mode: ProcessStartMode.detached,
    );
    
    print('LocalSend app launched with text message.');
    print('The app should open with your message ready to send.');
  } catch (e) {
    print('Failed to launch LocalSend app: $e');
    print('Falling back to direct argument passing...');
    
    // Alternative: Print instructions for manual use
    print('');
    print('To send this text, run:');
    print('localsend --text "$text"');
    print('');
    print('Or copy this command and run the main LocalSend app:');
    print('localsend_app --text "$text"');
  }
}

void _printUsage(ArgParser parser) {
  print('The LocalSend CLI to send and receive files locally.');
  print('');
  print('Usage: ${path.basename(Platform.executable)} [options] [files...]');
  print('');
  print('Examples:');
  print('  ${path.basename(Platform.executable)} -t "Hello World"     # Send text message');
  print('  ${path.basename(Platform.executable)} --text "Hello"       # Send text message');
  print('  ${path.basename(Platform.executable)} -m "Hello"           # Send text message (alias)');
  print('  ${path.basename(Platform.executable)} -s                   # Setup client to send files');
  print('  ${path.basename(Platform.executable)} -r                   # Start server to receive files');
  print('');
  print('Options:');
  print(parser.usage);
}
