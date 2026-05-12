return {
  { "tpope/vim-fugitive", cmd = { "Git", "GBrowse", "Gdiffsplit", "Gread", "Gwrite" } },
  { "tpope/vim-rhubarb", dependencies = { "tpope/vim-fugitive" } },
}
