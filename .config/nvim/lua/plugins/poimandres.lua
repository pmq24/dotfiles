return { 
  'olivercederborg/poimandres.nvim',
  config = function()
    require('poimandres').setup {
      -- leave this setup function empty for default config
      -- or refer to the configuration section
      -- for configuration options
    }
  end,
  lazy = false,
	name = "Poimandres colorscheme for Neovim written in Lua",
}
