{env, ...}: {
  programs.plasma.configFile."plasma-localerc".Formats =
    {LANG = env.locale.language;} // env.locale.formats;
}
