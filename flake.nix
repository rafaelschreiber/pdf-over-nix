{
  description = "A-SIT PDF-Over";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.11";

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs {
          inherit system;
        };

        pname = "PDF-Over";
        version = "4.4.8";
      in 
      {
        packages.default = pkgs.maven.buildMavenPackage rec {
          inherit pname version;

          src = pkgs.fetchFromGitHub {
            owner = "a-sit";
            repo = pname;
            rev = "pdf-over-${version}";
            hash = "sha256-CAWNHOFddoKGasT/+AZS/TiehbW586ObAhwlfqbpLq8=";
          };

          mvnHash = "sha256-WVl3PQopiNG939RO/vd7gMU66FlxyNK6AO0mjvVdSI0=";

          mvnFlags = [
            "-DskipTests"
          ];

          buildInputs = [
            pkgs.gtk3
            pkgs.glib
            pkgs.gsettings-desktop-schemas

            pkgs.cairo
            pkgs.pango
            pkgs.harfbuzz
            pkgs.gdk-pixbuf
            
            pkgs.xorg.libX11
            pkgs.xorg.libXtst
            pkgs.xorg.libXi
            pkgs.xorg.libXrender
            pkgs.xorg.libXext
            pkgs.xorg.libXt

            pkgs.libfido2
            pkgs.xdg-utils
          ];

          nativeBuildInputs = [
            pkgs.makeWrapper
            pkgs.wrapGAppsHook3
            pkgs.copyDesktopItems
          ];

          installPhase = ''
            runHook preInstall

            APPDIR=$(find pdf-over-gui/target/staging -mindepth 1 -maxdepth 1 | head -n1)

            mkdir -p $out/bin
            mkdir -p $out/share/pdf-over
            mkdir -p $out/share/icons/hicolor/256x256/apps

            cp -r "$APPDIR"/* $out/share/pdf-over/
            cp $out/share/pdf-over/icons/icon.png $out/share/icons/hicolor/256x256/apps/pdf-over.png

            # Creating wrapper script to start PDF-OVer
            cat > $out/bin/pdf-over <<EOF
            #!/bin/sh

            export GDK_BACKEND=x11,wayland

            export PATH="${pkgs.lib.makeBinPath [
              pkgs.xdg-utils
              pkgs.glib
            ]}:$PATH"

            export LD_LIBRARY_PATH="${
            pkgs.lib.makeLibraryPath [
                pkgs.gtk3
                pkgs.glib

                pkgs.cairo
                pkgs.pango
                pkgs.harfbuzz
                pkgs.gdk-pixbuf

                pkgs.xorg.libX11
                pkgs.xorg.libXtst
                pkgs.xorg.libXi
                pkgs.xorg.libXrender
                pkgs.xorg.libXext
                pkgs.xorg.libXt

                pkgs.libfido2
            ]
            }"

            export XDG_DATA_DIRS="${pkgs.gsettings-desktop-schemas}/share/gsettings-schemas/${pkgs.gsettings-desktop-schemas.name}:\
              ${pkgs.gtk3}/share/gsettings-schemas/${pkgs.gtk3.name}:\
              ${pkgs.gtk3}/share:$XDG_DATA_DIRS"

            exec ${pkgs.jre}/bin/java -cp "$out/share/pdf-over/lib/*" at.asit.pdfover.gui.Main "\$@"
            EOF

            chmod +x $out/bin/pdf-over
            
            runHook postInstall
          '';

          desktopItems = [
            (pkgs.makeDesktopItem {
              name = "pdf-over";
              desktopName = "A-SIT PDF-Over";

              exec = "pdf-over";

              icon = "pdf-over";

              comment = "PDF signing application";

              categories = [
                "Office"
                "Utility"
              ];

              startupNotify = true;

              terminal = false;
            })
          ];

          meta = with pkgs.lib; {
            description = "A-SIT PDF-Over";
            license = licenses.eupl12;
            platforms = platforms.all;
          };
        };
      }
    );
}