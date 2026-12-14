{
  description = "code-server as a stack for homelab-ngx";

  outputs = _: {
    nixosModules.default = ./stack.nix;
  };
}
