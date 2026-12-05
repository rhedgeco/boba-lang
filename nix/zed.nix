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

  config = {
    # generate the zed settings file
    # we recursively merge the overrides so a user can override the generated settings
    files.".zed/settings.json".json = lib.recursiveUpdate zed.settings overrides;

    # create an empty overrides settings file if one doesn't exist
    files.".zed/overrides.json".copyMode = "seed";
    files.".zed/overrides.json".json = { };
  };
}
