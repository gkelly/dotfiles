{ ... }:

{
  programs.helix = {
    enable = true;
    defaultEditor = true;
    settings = {
      theme = "autumn";
      editor.mouse = false;
    };
  };
}
