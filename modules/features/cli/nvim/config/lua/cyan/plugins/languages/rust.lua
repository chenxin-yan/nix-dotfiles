return {
  {
    'romus204/tree-sitter-manager.nvim',
    opts = { ensure_installed = { 'rust', 'ron' } },
  },
  {
    'neovim/nvim-lspconfig',
    opts = {
      servers = {
        rust_analyzer = {
          settings = {
            ['rust-analyzer'] = {
              check = { command = 'clippy' },
            },
          },
        },
      },
    },
  },
}
