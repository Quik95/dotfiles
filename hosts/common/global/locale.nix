{env, ...}: {
  time.timeZone = "Europe/Warsaw";

  i18n.defaultLocale = env.locale.language;
  i18n.extraLocaleSettings = env.locale.formats;

  console.keyMap = "pl2";
}
