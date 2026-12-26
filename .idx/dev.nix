{ pkgs, ... }: {
  channel = "stable-24.11";

  packages = [
    pkgs.jdk17
    pkgs.unzip
    pkgs.python3
    pkgs.python3Packages.jsonschema
    pkgs.python3Packages.pillow
  ];

  env = {};

  idx = {
    extensions = [
      "Dart-Code.dart-code"
      "Dart-Code.flutter"
    ];

    workspace = {
      onCreate = {
        pub-get = "flutter pub get";
      };
    };

    previews = {
      enable = true;
      previews = {
        android = {
          command = [
            "flutter"
            "run"
            "--machine"
            "-d"
            "android"
            "-d"
            "localhost:5555"
            "--flavor"
            "book1"
            "-t"
            "lib/main/main_book1.dart"
          ];
          manager = "flutter";
        };
      };
    };
  };
}
