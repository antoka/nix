{ ... }:

{
  programs.git = {
    enable = true;
    settings = {
      init.defaultBranch = "main";
      user.name = "Adam Antok";
      user.email = "adam@antok.me";
    };
  };
}
