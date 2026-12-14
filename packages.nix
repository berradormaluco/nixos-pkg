{ pkgs, lib, ... }:
let
  jsonFile = ./packages.json;
  raw = if builtins.pathExists jsonFile then lib.trim (builtins.readFile jsonFile) else "";
  data =
    if raw != "" then
      builtins.fromJSON raw
    else
      { packages = [ ]; fonts = [ ]; };
  resolve = name: lib.getAttrFromPath (lib.splitString "." name) pkgs;
in
{
  environment.systemPackages = [ pkgs.jq ] ++ map resolve (lib.unique (data.packages or [ ]));
  fonts.packages = map resolve (lib.unique (data.fonts or [ ]));
}
