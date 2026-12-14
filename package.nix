{
  stdenv,
  fetchurl,
  autoPatchelfHook,
}:

# Use the standalone release so a first start doesn't compile VS Code.
let
  release =
    {
      x86_64-linux = {
        arch = "amd64";
        sha256 = "d3f85e164e984c41c763fe15583a3c12644849fa353f10a04c48e96a5a4ff210";
      };
      aarch64-linux = {
        arch = "arm64";
        sha256 = "be3c30e6e4269081324c52347035f1cb50a9f2f7ff22ede7fe5a20a9a8894b59";
      };
    }
    .${stdenv.hostPlatform.system};
in
stdenv.mkDerivation (finalAttrs: {
  pname = "code-server";
  version = "4.150.0";
  src = fetchurl {
    url = "https://github.com/coder/code-server/releases/download/v${finalAttrs.version}/code-server-${finalAttrs.version}-linux-${release.arch}.tar.gz";
    inherit (release) sha256;
  };

  nativeBuildInputs = [ autoPatchelfHook ];
  buildInputs = [ stdenv.cc.cc.lib ];
  dontBuild = true;
  dontStrip = true;
  installPhase = ''
    mkdir -p "$out"
    cp -R . "$out/"
    # The desktop sign-in broker needs GTK and WebKit on the server.
    # The browser editor has no desktop session for it.
    rm -f "$out/lib/vscode/extensions/microsoft-authentication/dist/"{msal-node-runtime.node,libmsalruntime.so}
  '';
})
