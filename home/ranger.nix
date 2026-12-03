{ config, pkgs, lib, machine, opts, ... }:
{
  programs.ranger = {
    enable = true;
    extraConfig = ''
      set show_hidden true
      set preview_max_size 1048576
      map <CR> move right=1
      map l eval fm.move(right=1) if fm.thisfile.is_directory else fm.edit_file(fm.thisfile.path)
    '';
  };

  # Ranger prefers xclip over wl-copy even in a Wayland session.
  xdg.configFile."ranger/commands.py".text = ''
    import os
    import subprocess

    from ranger.config.commands import yank as DefaultYank


    class yank(DefaultYank):
        def execute(self):
            if not os.environ.get("WAYLAND_DISPLAY"):
                return super().execute()

            mode = self.modes[self.arg(1)]
            text = "\n".join(self.get_selection_attr(mode))
            subprocess.run(
                ["${pkgs.wl-clipboard}/bin/wl-copy"],
                input=text,
                text=True,
                check=True,
            )
  '';
}
