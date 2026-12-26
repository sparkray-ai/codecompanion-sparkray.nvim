# codecompanion-sparkray.nvim

Community HTTP adapter for [CodeCompanion.nvim](https://github.com/olimorris/codecompanion.nvim) connecting to [SparkRay](https://sparkray.ai)'s OpenAI-compatible API (`https://api.sparkray.ai/v1`).

SparkRay provides chat models alongside image, video, and audio models billed pay-as-you-go from a single USD balance (see [live models & pricing](https://sparkray.ai/models) and the [OpenAI-compatible API guide](https://sparkray.ai/docs/openai-compatible)).

## Requirements

- Neovim 0.10+
- [codecompanion.nvim](https://github.com/olimorris/codecompanion.nvim)
- A SparkRay API key (`sk-sr-...`) from the [SparkRay console](https://sparkray.ai/console/keys), exported as `SPARKRAY_API_KEY`

## Installation (lazy.nvim)

```lua
{
  "olimorris/codecompanion.nvim",
  dependencies = {
    "sparkray-ai/codecompanion-sparkray.nvim",
  },
  opts = {
    adapters = {
      http = {
        sparkray = function()
          return require("codecompanion_sparkray")()
        end,
      },
    },
    interactions = {
      chat = { adapter = "sparkray" },
      inline = { adapter = "sparkray" },
    },
  },
}
```

## Inline Setup (No Extra Plugin)

Because the adapter extends CodeCompanion's built-in `openai_compatible` adapter, you can also configure it directly in your Neovim config without installing this plugin:

```lua
require("codecompanion").setup({
  adapters = {
    http = {
      sparkray = function()
        return require("codecompanion.adapters").extend("openai_compatible", {
          name = "sparkray",
          formatted_name = "SparkRay",
          env = {
            url = "https://api.sparkray.ai",
            chat_url = "/v1/chat/completions",
            models_endpoint = "/v1/models",
            api_key = "SPARKRAY_API_KEY",
          },
          schema = {
            model = {
              default = "anthropic/claude-sonnet-5.6/chat",
            },
          },
        })
      end,
    },
  },
})
```

## Notes

- SparkRay chat model IDs end in `/chat` (for example `anthropic/claude-sonnet-5.6/chat`, `anthropic/claude-opus-5.6/chat`, `openai/gpt-6.2-sol/chat`, `google/gemini-helium/chat`, `deepseek/v4.1-flash/chat`).
- `/v1/models` returns available models for your key; see the live catalog at [sparkray.ai/models](https://sparkray.ai/models) and machine-readable JSON at [sparkray.ai/api/agent](https://sparkray.ai/api/agent).

## License

MIT
