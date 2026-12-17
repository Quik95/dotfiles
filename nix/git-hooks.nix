{
  self,
  git-hooks,
  system,
}:
git-hooks.lib.${system}.run {
  src = self;
  hooks.alejandra.enable = true;
}
