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

  # generate the vscode settings file
  # we recursively merge the overrides so a user override the generated settings
  config.files.".vscode/settings.json".json = lib.recursiveUpdate vscode.settings overrides;

  # generate the recommended extensions file so vscode prompts to install them
  config.files.".vscode/extensions.json".json = {
    recommendations = lib.unique vscode.extensions;
  };

  # create an empty overrides file if one doesn't exist
  # it's gitignored, and anything set in it wins over the generated settings
  config.tasks."vscode:overrides" = {
    description = "Create .vscode/overrides.json if it doesn't exist";
    status = ''test -e "$DEVENV_ROOT/.vscode/overrides.json"'';
    exec = ''
      mkdir -p "$DEVENV_ROOT/.vscode"
      echo '{}' > "$DEVENV_ROOT/.vscode/overrides.json"
    '';
    before = [ "devenv:enterShell" ];
  };
}
