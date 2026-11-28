#!/bin/bash
set -e

echo "=== [Vercel] Instalando Flutter SDK estable ==="
if [ ! -d "_flutter" ]; then
  git clone https://github.com/flutter/flutter.git --depth 1 -b stable _flutter
fi

export PATH="$PATH:$(pwd)/_flutter/bin"

echo "=== [Vercel] Verificando version de Flutter ==="
flutter --version

echo "=== [Vercel] Preparando dependencias ==="
flutter config --no-analytics
flutter pub get

echo "=== [Vercel] Compilando Flutter Web para Produccion ==="
flutter build web --release

echo "=== [Vercel] Build finalizado con exito en build/web ==="
