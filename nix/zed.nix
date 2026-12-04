{
  lib,
  pkgs,
  config,
  ...
}:
let
  zed = config.zed;
  json = pkgs.formats.json { };
  override_path = "${config.devenv.root}/.zed/overrides.json";
  overrides =
    if builtins.pathExists override_path then
      builtins.fromJSON (builtins.readFile override_path)
    else
      { };
in
{
  # create an option so other modules can define zed config
  options.zed = {
    settings = lib.mkOption {
      description = "Settings to generate for zed with devenv";
      type = json.type;
      default = { };
    };
  };

  # generate the zed settings file
  # we recursively merge the overrides so a user override the generated settings
  config.files.".zed/settings.json".json = lib.recursiveUpdate zed.settings overrides;

  # create an empty overrides file if one doesn't exist
  # it's gitignored, and anything set in it wins over the generated settings
  config.tasks."zed:overrides" = {
    description = "Create .zed/overrides.json if it doesn't exist";
    status = ''test -e "$DEVENV_ROOT/.zed/overrides.json"'';
    exec = ''
      mkdir -p "$DEVENV_ROOT/.zed"
      echo '{}' > "$DEVENV_ROOT/.zed/overrides.json"
    '';
    before = [ "devenv:enterShell" ];
  };
}
