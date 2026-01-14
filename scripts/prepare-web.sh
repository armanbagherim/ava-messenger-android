#!/bin/sh -ve

# If bindings already exist and no forced rebuild, skip to speed up CI
if ls ./assets/vodozemac/vodozemac_bindings_dart* 1>/dev/null 2>&1 && [ -z "$FORCE_VODOZEMAC_REBUILD" ]; then
  echo "Existing vodozemac bindings found. Skipping rebuild. Set FORCE_VODOZEMAC_REBUILD=1 to force."
  exit 0
fi

# Clone (or update) the vodozemac sources
if [ -d .vodozemac ]; then
  echo "Reusing existing .vodozemac directory"
  (cd .vodozemac && git fetch --depth=1 origin && git reset --hard origin/HEAD)
else
  git clone --depth=1 https://github.com/famedly/dart-vodozemac.git .vodozemac
fi

cd .vodozemac
cargo install flutter_rust_bridge_codegen --locked
flutter_rust_bridge_codegen build-web --dart-root dart --rust-root $(readlink -f rust) --release
cd ..
rm -f ./assets/vodozemac/vodozemac_bindings_dart*
mv .vodozemac/dart/web/pkg/vodozemac_bindings_dart* ./assets/vodozemac/

# Keep .vodozemac in CI to leverage cache; remove locally to keep repo clean
if [ -z "$CI" ]; then
  rm -rf .vodozemac
fi
