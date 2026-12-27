{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  python3Packages,
  nixosTests,
  fetchurl,
}:
let
  pname = "open-webui";
  version = "0.14.3";

  src = fetchFromGitHub {
    owner = "open-webui";
    repo = "open-webui";
    tag = "v${version}";
    hash = "sha256-GQe3ETy15YefcNu089zRIjszoBKFA+9jK5j6guLluqg=";
  };

  python3Packages' = python3Packages.overrideScope (
    final: prev: {
      colbert-ai = python3Packages.colbert-ai.override {
        datasets = prev.datasets_3;
      };

      pydantic-monty = prev.pydantic-monty_1;
    }
  );

  frontend = buildNpmPackage rec {
    pname = "open-webui-frontend";
    inherit version src;

    # the backend for run-on-client-browser python execution
    # must match the version that is locked in package-lock.json
    pyodideVersion = "314.0.3";
    pyodide = fetchurl {
      hash = "sha256-oCgELZDbqedP377PNuqn1X6IvwrWGNnFBZ6xBAqnYSo=";
      url = "https://github.com/pyodide/pyodide/releases/download/${pyodideVersion}/pyodide-${pyodideVersion}.tar.bz2";
    };

    npmDepsHash = "sha256-DWLDQTBPL2ndsWDJP25hYieG1Y1DkQCvJU1T83aF4K8=";

    npmFlags = [ "--force" ];

    # Disabling `pyodide:fetch` as it downloads packages during `buildPhase`
    # Until this is solved, running python packages from the browser will not work.
    postPatch = ''
      substituteInPlace package.json \
        --replace-fail "npm run pyodide:fetch && " ""
    '';

    env = {
      CYPRESS_INSTALL_BINARY = "0"; # disallow cypress from downloading binaries in sandbox
      ONNXRUNTIME_NODE_INSTALL_CUDA = "skip";
    };

    preBuild = ''
      tar xf ${pyodide} -C static/
    '';

    installPhase = ''
      runHook preInstall

      mkdir -p $out/share
      cp -a build $out/share/open-webui

      runHook postInstall
    '';
  };
in
python3Packages'.buildPythonApplication (finalAttrs: {
  inherit pname version src;
  pyproject = true;

  build-system = with python3Packages; [ hatchling ];

  # Not force-including the frontend build directory as frontend is managed by the `frontend` derivation above.
  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail ', build = "open_webui/frontend"' ""
  '';

  env.HATCH_BUILD_NO_HOOKS = true;

  pythonRelaxDeps = true;

  dependencies =
    with python3Packages';
    [
      accelerate
      aiodns
      aiofiles
      aiohttp
      aiosqlite
      alembic
      anthropic
      apscheduler
      argon2-cffi
      async-timeout
      asyncssh
      authlib
      av
      azure-ai-documentintelligence
      azure-identity
      azure-storage-blob
      bcrypt
      beautifulsoup4
      boto3
      brotli
      chardet
      chromadb
      cryptography
      # overrideScope cannot be used for datasets, as that breaks accelerate's tests
      datasets_3
      ddgs
      einops
      fastapi
      faster-whisper
      fpdf2
      ftfy
      google-api-python-client
      google-auth-httplib2
      google-auth-oauthlib
      google-cloud-storage
      google-genai
      google-re2
      hiredis
      httpx
      httpx2
      icalendar
      itsdangerous
      jiter
      joserfc
      ldap3
      loguru
      lxml
      markdown
      mcp
      msoffcrypto-tool
      nltk
      olefile
      onnxruntime
      openai
      opencv-python-headless
      opensearch-py
      opentelemetry-api
      opentelemetry-exporter-otlp
      opentelemetry-instrumentation
      opentelemetry-instrumentation-aiohttp-client
      opentelemetry-instrumentation-fastapi
      opentelemetry-instrumentation-httpx
      opentelemetry-instrumentation-logging
      opentelemetry-instrumentation-redis
      opentelemetry-instrumentation-requests
      opentelemetry-instrumentation-sqlalchemy
      opentelemetry-instrumentation-system-metrics
      opentelemetry-sdk
      pandas
      pillow
      psycopg
      pyarrow
      pycrdt
      pydantic
      pydantic-monty
      pyjwt
      pymdown-extensions
      pyotp
      pypdf
      python-calamine
      python-dotenv
      python-multipart
      python-socketio
      python3-saml
      pytube
      qrcode
      rapidocr
      redis
      regex
      requests
      restrictedpython
      sentence-transformers
      sentencepiece
      snowballstemmer
      soundfile
      sqlalchemy
      starlette-compress
      starsessions
      tiktoken
      transformers
      uvicorn
      validators
      youtube-transcript-api
    ]
    ++ (with httpx.optional-dependencies; brotli ++ cli ++ http2 ++ socks ++ zstd)
    ++ uvicorn.optional-dependencies.standard
    ++ psycopg.optional-dependencies.c
    ++ pyjwt.optional-dependencies.crypto
    ++ sqlalchemy.optional-dependencies.asyncio
    ++ starsessions.optional-dependencies.redis;

  optional-dependencies = with python3Packages; {
    postgres = [
      pgvector
      psycopg2-binary
    ];

    mariadb = [
      mariadb
    ];

    all = [
      azure-search-documents
      colbert-ai
      elasticsearch
      oracledb
      pinecone
      playwright
      pymilvus
      pymongo
      qdrant-client
      weaviate-client
    ]
    ++ finalAttrs.passthru.optional-dependencies.mariadb
    ++ finalAttrs.passthru.optional-dependencies.postgres;
  };

  pythonImportsCheck = [ "open_webui" ];

  makeWrapperArgs = [
    "--set"
    "FRONTEND_BUILD_DIR"
    "${frontend}/share/open-webui"
  ];

  passthru = {
    tests = {
      inherit (nixosTests) open-webui;
    };
    updateScript = ./update.sh;
    inherit frontend;
  };

  meta = {
    changelog = "https://github.com/open-webui/open-webui/blob/${src.tag}/CHANGELOG.md";
    description = "Comprehensive suite for LLMs with a user-friendly WebUI";
    homepage = "https://github.com/open-webui/open-webui";
    mainProgram = "open-webui";
  };
})
