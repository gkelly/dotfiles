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

  settingsFile = pkgs.writeText "agy-settings.json" (builtins.toJSON settings);
  settingsPath = "${config.home.homeDirectory}/.gemini/antigravity-cli/settings.json";
  jq = lib.getExe pkgs.jq;
in
{
  # Managed keys win; permission lists keep agy's own entries and gain ours.
  home.activation.agySettings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    agySettings=${lib.escapeShellArg settingsPath}
    agyCurrent='{}'
    if [[ -e $agySettings ]]; then
      agyCurrent=$(<"$agySettings")
    fi

    if ! agyMerged=$(${jq} -n --argjson cur "$agyCurrent" --slurpfile managed ${settingsFile} '
      $managed[0] as $m
      | ($cur * $m)
      | .permissions |= with_entries(
          .key as $k
          | ($cur.permissions[$k] // []) as $old
          | .value = $old + ((.value // []) - $old)
        )
    '); then
      warnEcho "Not updating $agySettings: it is not valid JSON"
    elif [[ $agyMerged != "$(${jq} . <<<"$agyCurrent")" ]]; then
      verboseEcho "Updating $agySettings"
      printf '%s\n' "$agyMerged" | run install -D -m 0644 /dev/stdin "$agySettings"
    fi
    unset agySettings agyCurrent agyMerged
  '';
}
