
{ pkgs, ... }:  # <- Add pkgs argument

{
  imports = [
    # ./example.nix
  ];

  environment.systemPackages = with pkgs; [  # <- Use pkgs.
    unityhub
    openjdk21
    gnumake
    nodejs_25
    python313
    google-chrome
    stdenv.cc.libc  # <- libgcc -> stdenv.cc.libc 
    nodePackages.pnpm
    cmake
    fuse
    nextdns
    expat
    # vscode # Use hydenix's vscode
  ];
}
