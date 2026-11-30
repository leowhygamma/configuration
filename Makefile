#!
updateconfig:
	@cp -r /etc/nixos /home/leo/Documents/configuration
	@echo "configuration.nix has been updated."

updategit:
	git add .
	git status
