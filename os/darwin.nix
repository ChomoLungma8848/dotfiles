{ pkgs, ... }:
{
  imports = [
    ./tailscale.nix
  ];

  nixpkgs.hostPlatform = "aarch64-darwin";

  # タイムゾーン
  time.timeZone = "Asia/Tokyo";

  # ログインシェルの登録 (fish の設定内容は home/ 側)
  programs.fish.enable = true;
  # nix-darwin がシェルを変更できるのは knownUsers に入れたユーザーのみ。
  # uid は既存ユーザーの値 (`id -u`) と一致させる必要がある
  users.knownUsers = [ "chomo" ];
  users.users.chomo = {
    uid = 501;
    home = "/Users/chomo";
    shell = pkgs.fish;
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIA9K6N0Zu4qV8WJLlJmHS4M8XBrlPJn4YADK9u1BJGaI chomo_lungma@icloud.com"
    ];
  };

  services.openssh.enable = true;

  power.sleep.computer = "never";
  power.restartAfterPowerFailure = true;
  # homebrew / system.defaults などユーザー単位の設定を適用する対象
  system.primaryUser = "chomo";

  # GUI アプリのうち nixpkgs に無い・macOS では不向きなものを cask で宣言する。
  # CLI は home/ 側で Nix から入れる
  homebrew = {
    enable = true;
    # 宣言が揃うまでは未宣言の brew パッケージを消さない。
    # 揃ったら "uninstall" (または "zap") に上げて宣言と実態を一致させる
    onActivation.cleanup = "none";
    casks = [ ];
  };

  # Nix設定
  nix = {
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      # substituter / 署名鍵の追加を home/ 側から行えるようにする
      trusted-users = [ "chomo" ];
    };
    # auto-optimise-store は macOS で store 破損の報告があるため定期実行で代替する
    optimise.automatic = true;
    gc = {
      automatic = true;
      interval = {
        Weekday = 0;
        Hour = 3;
        Minute = 0;
      };
      options = "--delete-older-than 7d";
    };
  };

  system.stateVersion = 6;
}
