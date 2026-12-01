# Install the prebuilt Xiaomi MiMo Desktop app; its derivation ships the
# .desktop entry and hicolor icon, so only the package needs adding.
{ mimoPackage, ... }: { home.packages = [ mimoPackage ]; }
