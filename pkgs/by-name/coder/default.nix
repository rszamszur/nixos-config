{
  lib,
  channel ? "stable",
  fetchurl,
  installShellFiles,
  makeBinaryWrapper,
  terraform,
  stdenvNoCC,
  unzip,
}:

let
  inherit (stdenvNoCC.hostPlatform) system;

  channels = {
    stable = {
      version = "2.39.9";
      hash = {
        x86_64-linux = "sha256-xQkuqVbRZ7M3vTYV4az358I3yqZUXID6nOFv8XKSj2w=";
        x86_64-darwin = "sha256-P/ExK2CoGHpkFFIz0f0c+ILbNsOhB74dqOIhNYJxNU0=";
        aarch64-linux = "sha256-zXHGVC9IPJtl2IMjwqgKwAqKojDrHJI6ZJfRxCesWQs=";
        aarch64-darwin = "sha256-NELtuoE8YW0Q7dBu9yCbxw6L15XRiFtrKle7pFW4UKE=";
      };
    };
    mainline = {
      version = "2.40.4";
      hash = {
        x86_64-linux = "sha256-N9ypdlGFRnAlla51jb25Yg/Llati7nlRvA79oAndPYo=";
        x86_64-darwin = "sha256-khXIw1uMF9ZITUx+ruZQ1PV83ZLLqSqx9UC3rHcFuxA=";
        aarch64-linux = "sha256-Kz8w+qrV1gdwtOt7ZMjeBGkaHSld04iBC8z1oWIAmAQ=";
        aarch64-darwin = "sha256-h4vR3WWA6T9mHMTwDXUR5jAGIThbXyx1jnd9gDosr30=";
      };
    };
  };
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "coder";
  version = channels.${channel}.version;
  src = fetchurl {
    hash = (channels.${channel}.hash).${system};

    url =
      let
        systemName =
          {
            x86_64-linux = "linux_amd64";
            aarch64-linux = "linux_arm64";
            x86_64-darwin = "darwin_amd64";
            aarch64-darwin = "darwin_arm64";
          }
          .${system};

        ext =
          {
            x86_64-linux = "tar.gz";
            aarch64-linux = "tar.gz";
            x86_64-darwin = "zip";
            aarch64-darwin = "zip";
          }
          .${system};
      in
      "https://github.com/coder/coder/releases/download/v${finalAttrs.version}/coder_${finalAttrs.version}_${systemName}.${ext}";
  };

  nativeBuildInputs = [
    installShellFiles
    makeBinaryWrapper
    unzip
  ];

  unpackPhase = ''
    runHook preUnpack

    case $src in
        *.tar.gz) tar -xz -f "$src" ;;
        *.zip)    unzip      "$src" ;;
    esac

    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    install -D -m755 coder $out/bin/coder

    runHook postInstall
  '';

  postInstall = ''
    wrapProgram $out/bin/coder \
      --prefix PATH : ${lib.makeBinPath [ terraform ]}
  '';

  # integration tests require network access
  doCheck = false;

  meta = {
    description = "Provision remote development environments via Terraform";
    homepage = "https://coder.com";
    license = lib.licenses.agpl3Only;
    mainProgram = "coder";
  };

})
