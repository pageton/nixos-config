# Install the Herdr desktop app. Distinct from home/ai/herdr.nix, which
# configures the unrelated `herdr` CLI from aiPackages (llm-agents).
{ herdrAppPackage, ... }: { home.packages = [ herdrAppPackage ]; }
