local M = {}

M.default_model = "anthropic/claude-sonnet-5.6/chat"

M.fallback_models = {
  "anthropic/claude-sonnet-5.6/chat",
  "anthropic/claude-opus-5.6/chat",
  "openai/gpt-6.2-sol/chat",
  "google/gemini-helium/chat",
  "deepseek/v4.1-flash/chat",
}

---Filter an OpenAI `/v1/models` data array down to SparkRay chat models (`*/chat`).
---@param data table[]|nil
---@return string[]
function M.filter_chat_models(data)
  if type(data) ~= "table" then
    return {}
  end

  local out = {}
  for _, item in ipairs(data) do
    if type(item) == "table" and type(item.id) == "string" and item.id:sub(-5) == "/chat" then
      table.insert(out, item.id)
    end
  end
  return out
end

---Build a CodeCompanion HTTP adapter for SparkRay's OpenAI-compatible API.
---@param overrides? table Optional adapter overrides merged via `vim.tbl_deep_extend`
---@return table
function M.extend(overrides)
  local base = {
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
        default = M.default_model,
      },
    },
  }

  local merged = base
  if type(overrides) == "table" then
    if vim and vim.tbl_deep_extend then
      merged = vim.tbl_deep_extend("force", base, overrides)
    else
      for k, v in pairs(overrides) do
        merged[k] = v
      end
    end
  end

  return require("codecompanion.adapters").extend("openai_compatible", merged)
end

return setmetatable(M, {
  __call = function(_, overrides)
    return M.extend(overrides)
  end,
})
