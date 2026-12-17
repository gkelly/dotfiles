{
  config,
  lib,
  pkgs,
  ...
}:

let
  # agy rewrites its settings.json itself (model, trusted workspaces, ...), so
  # it cannot be a read-only store symlink. Merge these keys into it instead.
  settings = {
    enableTerminalSandbox = true;
    toolPermission = "proceed-in-sandbox";

    # The sandbox exposes only what read_file rules allow. agy re-executes its
    # own binary inside it, which needs the store's dynamic loader, and the
    # profile links let Nix-installed tools resolve on PATH.
    permissions.allow = [
      "read_file(/nix)"
      "read_file(${config.home.homeDirectory}/.nix-profile)"
      "read_file(${config.xdg.stateHome}/nix)"
    ];
  };

  settingsFile = (pkgs.formats.json { }).generate "agy-settings.json" settings;
  settingsPath = "${config.home.homeDirectory}/.gemini/antigravity-cli/settings.json";
  jq = lib.getExe pkgs.jq;
in
{
  # Managed keys win; permissions.allow keeps agy's own entries and gains ours.
  home.activation.agySettings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    agySettings=${lib.escapeShellArg settingsPath}
    if [[ ! -e $agySettings ]]; then
      verboseEcho "Creating $agySettings"
      run install -D -m 0644 ${settingsFile} "$agySettings"
    elif ! agyMerged=$(${jq} -s '
      .[0] * .[1] * {
        permissions: {
          allow: ((.[0].permissions.allow // []) + .[1].permissions.allow | unique)
        }
      }
    ' "$agySettings" ${settingsFile}); then
      warnEcho "Not updating $agySettings: it is not valid JSON"
    elif [[ $agyMerged != "$(${jq} . "$agySettings")" ]]; then
      verboseEcho "Updating $agySettings"
      printf '%s\n' "$agyMerged" | run install -D -m 0644 /dev/stdin "$agySettings"
    fi
    unset agySettings agyMerged
  '';
}
