#!
updateconfig:
	@cp /etc/nixos/configuration.nix /home/leo/Documents/configuration/nixos/configuration.nix
	@echo "configuration.nix has been updated."

updategit:
	git status
	git add .

TempBreak:
