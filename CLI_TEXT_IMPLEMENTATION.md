# LocalSend CLI Text Sharing Implementation

## Overview
This implementation adds text message sharing functionality to the LocalSend CLI, allowing users to send text messages directly from the command line using commands like:

```bash
localsend --text "Hello World"
localsend -t "Quick message"
localsend --message "Another message"
localsend -m "Short form"
```

## Implementation Details

### 1. CLI Argument Parser Enhancement (`cli/lib/main.dart`)

**Changes Made:**
- Added `--text` / `-t` option for text messages
- Added `--message` / `-m` option as an alias
- Enhanced usage help with examples
- Added `_sendText()` function to handle text message processing

**Key Features:**
- Supports both `--text` and `--message` (with short forms `-t` and `-m`)
- Provides clear usage examples in help output
- Attempts to launch main LocalSend app with text argument
- Fallback instructions if app launch fails

### 2. Main App Argument Processing (`app/lib/provider/selection/selected_sending_files_provider.dart`)

**Changes Made to `LoadSelectionFromArgsAction`:**
- Added support for `--text`, `-t`, `--message`, and `-m` flags
- Processes text arguments and converts them to `CrossFile` objects using `AddMessageAction`
- Maintains state tracking for argument parsing with `nextText` flag

**Flow:**
1. Detects text-related flags (`--text`, `-t`, `--message`, `-m`)
2. Sets `nextText = true` to capture the following argument
3. Processes the text content using existing `AddMessageAction`
4. Converts text to UTF-8 encoded `CrossFile` with `.txt` extension

### 3. Text to File Conversion

**Existing Infrastructure Used:**
The implementation leverages the existing `AddMessageAction` class which:
- Converts text to UTF-8 bytes: `utf8.encode(message)`
- Creates a `CrossFile` with:
  - Random UUID filename ending in `.txt`
  - `FileType.text` designation
  - UTF-8 encoded bytes in the `bytes` field
  - Proper size calculation

## Usage Examples

### CLI Usage
```bash
# Send a text message
localsend --text "Hello, this is a test message!"

# Using short form
localsend -t "Quick message"

# Using message alias
localsend --message "Another way to send text"
localsend -m "Short form"

# Help
localsend --help
```

### Main App Usage
```bash
# Direct app invocation with text
localsend_app --text "Hello World"
localsend_app -t "Quick message"
```

## Technical Implementation

### File Structure
```
cli/lib/main.dart                                    # CLI entry point with text support
app/lib/provider/selection/selected_sending_files_provider.dart  # Argument processing
app/test/unit/provider/selected_sending_files_provider_test.dart # Tests for text functionality
```

### Code Flow
1. **CLI** parses `--text` argument and launches main app
2. **Main App** receives arguments in `preInit()`
3. **LoadSelectionFromArgsAction** processes text flags
4. **AddMessageAction** converts text to `CrossFile`
5. **GUI** displays text as ready-to-send message

### Error Handling
- Empty or whitespace-only text messages are ignored
- Multiple text arguments are supported
- Graceful fallback if app launch fails

## Testing

A comprehensive test suite was created in `selected_sending_files_provider_test.dart` that verifies:
- `--text` argument processing
- `-t` short form support
- `--message` and `-m` alias support
- Empty text handling (should be ignored)
- Multiple text message support
- Proper UTF-8 encoding and `CrossFile` creation

### Test Cases
- Single text message with `--text`
- Short form with `-t`
- Message alias with `--message` and `-m`
- Empty text rejection
- Multiple text arguments in one command

## Integration with Existing Features

This implementation integrates seamlessly with LocalSend's existing architecture:
- Uses existing `AddMessageAction` for text processing
- Leverages current argument parsing infrastructure
- Works with existing GUI message display
- Compatible with current file sharing workflow

## Future Enhancements

Potential improvements could include:
- Pipe input support: `echo "text" | localsend --text -`
- File input support: `localsend --text-file message.txt`
- Multi-line text support with proper escaping
- Direct CLI-to-CLI text sending without GUI

## Backward Compatibility

This implementation maintains full backward compatibility:
- All existing CLI functionality remains unchanged
- File path arguments continue to work as before
- No breaking changes to existing APIs or workflows