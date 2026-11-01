{
  description = "Nixos config flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nvf = {
      url = "github:NotAShelf/nvf";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # hyprsplit's lua library (init.lua); the c++ plugin is deprecated and does not build
    # against hyprland 0.56.
    hyprsplit = {
      url = "github:shezdy/hyprsplit";
      flake = false;
    };
  };

  outputs = {
    self,
    nixpkgs,
    home-manager,
    ...
  } @ inputs: {
    # use "nixos", or your hostname as the name of the configuration
    # it's a better practice than "default" shown in the video
    nixosConfigurations.ju = nixpkgs.lib.nixosSystem {
      specialArgs = {inherit inputs;};
      modules = [
        ./configuration.nix
        # inputs.home-manager.nixosModules.default
        # inputs.nvf.homeManagerModules.default # <- this imports the home-manager module that provides the options
        home-manager.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.backupFileExtension = "backup";
          home-manager.extraSpecialArgs = {inherit (inputs) nvf hyprsplit;};
          home-manager.users.ju = import ./home.nix;
          home-manager.sharedModules = [
            inputs.nvf.homeManagerModules.default
          ];
        }
      ];
    };
  };
}
