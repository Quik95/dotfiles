return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        nixd = {},
        -- The lang.nix extra enables nil, which is not installed.
        nil_ls = { enabled = false },
      },
    },
  },
}
