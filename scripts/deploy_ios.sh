#!/bin/bash

# Script para desplegar iOS a Firebase App Distribution
# Requisitos:
# 1. Cuenta de desarrollador de Apple (gratuita o de pago)
# 2. Xcode instalado
# 3. Firebase CLI configurado (firebase login)
# 4. Firma configurada en Xcode (Automático o Manual)

set -e

echo "🚀 Iniciando despliegue de iOS a Firebase App Distribution..."

# Colores para output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Verificar que estamos en el directorio correcto
if [ ! -f "pubspec.yaml" ]; then
    echo -e "${RED}❌ Error: Debes ejecutar este script desde la raíz del proyecto${NC}"
    exit 1
fi

# Verificar Firebase CLI
if ! command -v firebase &> /dev/null; then
    echo -e "${RED}❌ Error: Firebase CLI no está instalado${NC}"
    echo "Instala con: npm install -g firebase-tools"
    exit 1
fi

# Verificar que Firebase está autenticado
if ! firebase projects:list &> /dev/null; then
    echo -e "${YELLOW}⚠️  Firebase no está autenticado. Iniciando login...${NC}"
    firebase login
fi

# Construir el IPA
echo -e "${GREEN}📦 Construyendo IPA para iOS...${NC}"
flutter build ipa --release

# Verificar que el IPA se construyó correctamente
IPA_PATH="build/ios/ipa/wellness_app.ipa"
if [ ! -f "$IPA_PATH" ]; then
    echo -e "${RED}❌ Error: No se encontró el IPA en $IPA_PATH${NC}"
    echo "Verifica que la construcción fue exitosa"
    exit 1
fi

echo -e "${GREEN}✅ IPA construido exitosamente${NC}"
echo -e "${YELLOW}📊 Tamaño del IPA:${NC}"
ls -lh "$IPA_PATH"

# Subir a Firebase App Distribution
echo -e "${GREEN}☁️  Subiendo a Firebase App Distribution...${NC}"
firebase appdistribution:distribute "$IPA_PATH" \
    --app "1:921038937535:ios:68bb27d150a7f8984c550a" \
    --release-notes "Build de iOS - $(date '+%Y-%m-%d %H:%M:%S')" \
    --groups "testers"

echo -e "${GREEN}✅ Despliegue completado exitosamente!${NC}"
echo -e "${YELLOW}📱 Los testers recibirán una notificación para descargar la app${NC}"
