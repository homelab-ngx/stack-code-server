{ pkgs, ... }:

let
  codeServer = pkgs.callPackage ./package.nix { };
  home = "/var/lib/code-server";
  workspace = "${home}/workspace";

  # Only root can read the optional secret. Give code-server a fresh
  # config in /run so it never writes a password into the user's home.
  configure = pkgs.writeShellScript "code-server-config" ''
    set -eu
    umask 077
    config=/run/code-server.yaml
    if [ -e /run/secrets/PASSWORD ]; then
      ${pkgs.jq}/bin/jq -n --rawfile password /run/secrets/PASSWORD \
        '{auth: "password", password: $password}' > "$config"
    else
      echo 'auth: none' > "$config"
    fi
    chgrp code-server "$config"
    chmod 0440 "$config"
  '';
in
{
  # Login shells in the terminal take their PATH from the system profile.
  programs.git.enable = true;

  users.groups.code-server = { };
  users.users.code-server = {
    isSystemUser = true;
    group = "code-server";
    inherit home;
    shell = pkgs.bashInteractive;
  };

  systemd.tmpfiles.rules = [
    "d ${home} 0700 code-server code-server -"
    "d ${workspace} 0700 code-server code-server -"
  ];

  systemd.services.code-server = {
    description = "code-server";
    wantedBy = [ "multi-user.target" ];
    path = [
      pkgs.git
      pkgs.bashInteractive
    ];
    serviceConfig = {
      User = "code-server";
      Group = "code-server";
      WorkingDirectory = workspace;
      ExecStartPre = "+${configure}";
      ExecStart = ''
        ${codeServer}/bin/code-server \
          --config /run/code-server.yaml \
          --bind-addr 0.0.0.0:8080 \
          --disable-proxy --disable-telemetry --disable-update-check \
          ${workspace}
      '';
      ExecStopPost = "+${pkgs.coreutils}/bin/rm -f /run/code-server.yaml";
      Restart = "on-failure";
      NoNewPrivileges = true;
      PrivateTmp = true;
    };
  };
}
