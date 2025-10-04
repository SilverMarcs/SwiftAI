# SwiftAI Chat App

A modern SwiftUI chat application with OpenAI integration, featuring streaming responses, image support, and function calling capabilities.

## Features

- **Chat Streaming**: Real-time streaming of AI responses
- **Image Support**: Attach images to messages using PhotosPicker
- **Function Calling**: Sample tool/function calling implementation with interactive result submission
- **Configurable Settings**: Customize API key, base URL, and model
- **Persistent Settings**: Settings saved using AppStorage
- **Modern SwiftUI**: Built with latest SwiftUI patterns using @Observable
- **Clean Architecture**: Modular structure with separate models, services, and views

## Setup

1. Open the project in Xcode
2. Build and run the app
3. Tap the gear icon to configure:
   - API Key (required)
   - Base URL (default: api.openai.com)
   - Model (default: gpt-4o)

## Using OpenRouter

To use OpenRouter instead of OpenAI:

1. Set Base URL to: `openrouter.ai/api/v1`
2. Use your OpenRouter API key
3. Set model to an OpenRouter model like: `anthropic/claude-3.5-sonnet` or `openai/gpt-4o`

The app will automatically parse `openrouter.ai/api/v1` into:
- Host: `openrouter.ai`
- Base Path: `/api/v1`

You can also use the full URL: `https://openrouter.ai/api/v1`

## Usage

### Sending Messages
- Type your message in the text field
- Optionally attach an image using the photo icon
- Tap the send button

### Function Calling
The app includes a sample `getCurrentWeather` function:
- When the AI decides to call a function, you'll see the function details
- Enter a mock result in the text field
- Submit the result to continue the conversation

### Clear Chat
- Use the trash icon in the toolbar to clear the current session

## Requirements

- iOS 17.0+ / macOS 14.0+
- Xcode 15.0+
- Swift 5.9+

## Notes

- No conversation persistence (session-based only)
- Settings are stored using UserDefaults
- Tool results must be manually entered (demonstration purposes)