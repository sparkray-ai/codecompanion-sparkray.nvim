package.path = "./lua/?.lua;./lua/?/init.lua;" .. package.path

local captured_base
local captured_opts

package.loaded["codecompanion.adapters"] = {
  extend = function(base, opts)
    captured_base = base
    captured_opts = opts
    return { base = base, opts = opts }
  end,
}

local sparkray = require("codecompanion_sparkray")

-- Test 1: default adapter factory extends openai_compatible with verified SparkRay endpoints
local adapter = sparkray()
assert(captured_base == "openai_compatible", "expected openai_compatible base")
assert(adapter.opts.name == "sparkray", "expected adapter name sparkray")
assert(adapter.opts.formatted_name == "SparkRay", "expected formatted_name SparkRay")
assert(adapter.opts.env.url == "https://api.sparkray.ai", "expected api.sparkray.ai origin")
assert(adapter.opts.env.chat_url == "/v1/chat/completions", "expected /v1/chat/completions")
assert(adapter.opts.env.models_endpoint == "/v1/models", "expected /v1/models")
assert(adapter.opts.env.api_key == "SPARKRAY_API_KEY", "expected SPARKRAY_API_KEY")
assert(adapter.opts.schema.model.default == "anthropic/claude-sonnet-5.6/chat", "expected default chat model")

-- Test 2: overrides replace fields cleanly
local custom = sparkray.extend({
  schema = {
    model = {
      default = "openai/gpt-6.2-sol/chat",
    },
  },
})
assert(custom.opts.schema.model.default == "openai/gpt-6.2-sol/chat", "expected custom default model")

-- Test 3: filter_chat_models retains only /chat model IDs
local filtered = sparkray.filter_chat_models({
  { id = "anthropic/claude-sonnet-5.6/chat" },
  { id = "alibaba/z-image-turbo/text-to-image" },
  { id = "deepseek/v4.1-flash/chat" },
  { id = "bytedance/seedance-2.5/image-to-video" },
})
assert(#filtered == 2, "expected 2 chat models, got " .. tostring(#filtered))
assert(filtered[1] == "anthropic/claude-sonnet-5.6/chat")
assert(filtered[2] == "deepseek/v4.1-flash/chat")

assert(#sparkray.filter_chat_models(nil) == 0, "expected empty table for nil input")

print("All codecompanion-sparkray.nvim tests passed!")
