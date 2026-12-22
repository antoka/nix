{ ... }:

{
  programs.vim = {
    enable = true;
    extraConfig = ''
      set number
      set relativenumber
      set clipboard=unnamedplus
      filetype plugin indent on
      set autoindent
      set smartindent
      set smarttab
    '';
  };
}
