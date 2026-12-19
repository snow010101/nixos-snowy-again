{
	description = "as snowy like it was";

	inputs = {
		nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
		helium-flake.url = "github:oxcl/nix-flake-helium-browser";
		helium-flake.inputs.nixpkgs.follows = "nixpkgs";
		home-manager = {
			url = "github:nix-community/home-manager/master";
			inputs.nixpkgs.follows = "nixpkgs";
		};
		mango = {
			url = "github:mangowm/mango";
			inputs.nixpkgs.follows = "nixpkgs";
		};
		quickshell = {
			url = "git+https://git.outfoxxed.me/outfoxxed/quickshell";
			inputs.nixpkgs.follows = "nixpkgs";
		};
	};

	outputs = { self, nixpkgs, helium-flake, home-manager, ... }@inputs: {
		nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
			system = "x86_64-linux";
			modules = [
				({nixpkgs.overlays = [ helium-flake.overlays.default ]; })
				./configuration.nix
				inputs.mango.nixosModules.mango
				home-manager.nixosModules.home-manager
				{
					home-manager.useGlobalPkgs = true;
					home-manager.useUserPackages = true;
					home-manager.extraSpecialArgs = { inherit inputs; };
					home-manager.users.snowflake = import ./home;
				}
			];
		};
	};
}

