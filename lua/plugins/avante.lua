-- Session id estable por instancia de nvim, exigido por OpenCode Go
-- (https://opencode.ai/docs/console/go/#where-can-i-use-it)
local avante_session = nil

return {
  "yetone/avante.nvim",
  -- if you want to build from source then do `make BUILD_FROM_SOURCE=true`
  -- ⚠️ must add this setting! ! !
  build = vim.fn.has("win32") ~= 0 and "powershell -ExecutionPolicy Bypass -File Build.ps1 -BuildFromSource false"
    or "make",
  event = "VeryLazy",
  version = false, -- Never set this value to "*"! Never!
  ---@module 'avante'
  ---@type avante.Config
  opts = {
    -- add any opts here
    -- this file can contain specific instructions for your project
    instructions_file = "avante.md",
    -- OpenCode Go (suscripción): modelos baratos vía API compatible con OpenAI.
    -- Endpoint Go: https://opencode.ai/inference/go/openai/v1
    -- La clave se lee con ~/.local/bin/opencode-api-key (nunca versionada).
    provider = "opencode-go",
    providers = {
      ["opencode-go"] = {
        __inherited_from = "openai",
        endpoint = "https://opencode.ai/inference/go/openai/v1",
        model = "hy4-flash", -- 1M contexto · 60.700 req/5h · 0 días retención
        api_key_name = "cmd:opencode-api-key",
        timeout = 30000,
        -- OpenCode Go exige identificar el cliente y mandar un session id estable
        extra_headers = function(headers)
          headers["User-Agent"] = "avante.nvim/1.0"
          if not avante_session then
            avante_session = ("avante-%s-%s"):format(
              vim.fn.fnamemodify(vim.fn.getcwd() or ".", ":t"),
              vim.fn.strftime("%Y%m%dT%H%M%S")
            )
          end
          headers["x-opencode-session"] = avante_session
          return headers
        end,
        extra_request_body = {
          temperature = 0.7,
        },
      },
      mistral = {
        __inherited_from = "openai",
        endpoint = "https://api.mistral.ai/v1",
        model = "codestral-latest",
        api_key_name = "MISTRAL_API_KEY",
        timeout = 30000, -- Timeout in milliseconds
        extra_request_body = {
          temperature = 0.2,
          max_tokens = 8192,
        },
      },
      claude = {
        endpoint = "https://api.anthropic.com",
        model = "claude-sonnet-4-20250514",
        timeout = 30000, -- Timeout in milliseconds
        extra_request_body = {
          temperature = 0.75,
          max_tokens = 20480,
        },
      },
      moonshot = {
        endpoint = "https://api.moonshot.ai/v1",
        model = "kimi-k2-0711-preview",
        timeout = 30000, -- Timeout in milliseconds
        extra_request_body = {
          temperature = 0.75,
          max_tokens = 32768,
        },
      },
    },
  },
  dependencies = {
    "nvim-lua/plenary.nvim",
    "MunifTanjim/nui.nvim",
    { "ColinKennedy/mega.cmdparse", dependencies = { "ColinKennedy/mega.logging" } },
    --- The below dependencies are optional,
    "nvim-mini/mini.pick", -- for file_selector provider mini.pick
    "nvim-telescope/telescope.nvim", -- for file_selector provider telescope
    "hrsh7th/nvim-cmp", -- autocompletion for avante commands and mentions
    "ibhagwan/fzf-lua", -- for file_selector provider fzf
    "folke/snacks.nvim", -- for input provider snacks
    "nvim-tree/nvim-web-devicons", -- or echasnovski/mini.icons
    "zbirenbaum/copilot.lua", -- for providers='copilot'
    {
      -- support for image pasting
      "HakonHarnes/img-clip.nvim",
      event = "VeryLazy",
      opts = {
        -- recommended settings
        default = {
          embed_image_as_base64 = false,
          prompt_for_file_name = false,
          drag_and_drop = {
            insert_mode = true,
          },
          -- required for Windows users
          use_absolute_path = true,
        },
      },
    },
    {
      -- Make sure to set this up properly if you have lazy=true
      "MeanderingProgrammer/render-markdown.nvim",
      opts = {
        file_types = { "markdown", "Avante" },
      },
      ft = { "markdown", "Avante" },
    },
  },
}
