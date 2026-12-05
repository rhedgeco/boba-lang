{
  lib,
  pkgs,
  config,
  ...
}:
let
  vscode = config.vscode;
  json = pkgs.formats.json { };
  override_path = "${config.devenv.root}/.vscode/overrides.json";
  overrides =
    if builtins.pathExists override_path then
      builtins.fromJSON (builtins.readFile override_path)
    else
      { };
in
{
  # create an option so other modules can define vscode config
  options.vscode = {
    settings = lib.mkOption {
      description = "Settings to generate for vscode with devenv";
      type = json.type;
      default = { };
    };
    extensions = lib.mkOption {
      description = "Extension IDs to recommend in vscode";
      type = lib.types.listOf lib.types.str;
      default = [ ];
    };
  };

  config = {
    # generate the vscode settings file
    # we recursively merge the overrides so a user can override the generated settings
    files.".vscode/settings.json".json = lib.recursiveUpdate vscode.settings overrides;

    # generate the recommended extensions file so vscode prompts to install them
    files.".vscode/extensions.json".json = {
      recommendations = lib.unique vscode.extensions;
    };

    # create an empty overrides settings file if one doesn't exist
    files.".vscode/overrides.json".copyMode = "seed";
    files.".vscode/overrides.json".json = { };
  };
}
