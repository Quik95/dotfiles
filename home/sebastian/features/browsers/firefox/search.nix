{
  lib,
  searchEngines,
}: let
  mkSearchEngine = _: {
    name,
    alias,
    icon,
    template,
    queryParam,
    extraParams ? {},
  }: {
    inherit name;
    definedAliases = ["@${alias}"];
    iconMapObj."16" = icon;
    urls = [
      {
        inherit template;
        params =
          [
            {
              name = queryParam;
              value = "{searchTerms}";
            }
          ]
          ++ lib.attrsToList extraParams;
      }
    ];
  };
in {
  default = "google";
  privateDefault = "google";
  force = true;
  engines = lib.mapAttrs mkSearchEngine searchEngines;
}
