# camber_ai components and API

Give Flutter developers a Camber library for building AI interfaces that closely follow HeroUI’s visual style.

## In scope

- Build the separate `camber_ai` package, its public Dart API and gallery examples.
- Use HeroUI Pro as the primary visual reference. Draw interaction and API ideas from [shadcn AI](https://www.shadcn.io/ai), [assistant-ui](https://github.com/assistant-ui/assistant-ui) and [AI Elements attachments](https://elements.ai-sdk.dev/components/attachments).

## API

```dart
CPromptInput(
  status: chat.status,
  onSubmitted: chat.send,
  onStop: chat.stop,
)
```

The app provides the current reply, handles uploads and cancels requests. Camber manages focus, selection and scrolling. When someone scrolls up during a reply, the conversation stays in place until they return to the latest message.

This follows HeroUI’s [PromptInput](https://heroui.pro/docs/native/components/prompt-input), [ChatConversation](https://heroui.pro/docs/native/components/chat-conversation) and [ChatAttachment](https://heroui.pro/docs/native/components/chat-attachment). A shared runtime like [assistant-ui’s adapters](https://www.assistant-ui.com/docs/concepts/adapters) could save integration work but would require apps to map their state into a common model.

Follow [Camber API v2](./api-v2.md) and [camber_charts](../packages/camber_charts/README.md) for naming, theme inheritance and builders that accept app data.

The [component guide](../apps/site/content/docs/ai.md) covers the public constructors and examples. Import the [package entry point](../packages/camber_ai/lib/camber_ai.dart) alongside Camber. The [gallery](../apps/gallery/lib/pages/ai.dart) simulates a chat without connecting to a model.

## Implementation and verification

1. Let someone attach a file, send a prompt, read a streaming reply with code, stop it and retry.
2. Add sources, citations, reasoning summaries, tool calls and approvals.
3. Support interactive results, artifact previews, model selection and voice controls.

Use widget tests to verify scroll position, cancellation, attachment actions, approval decisions and preview switching. Check the gallery at phone and desktop widths and compile the documentation samples. Keep the app in charge of all network requests, recording and file access.
