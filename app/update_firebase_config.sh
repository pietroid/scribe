#!/usr/bin/env bash
set -euo pipefail

# update_firebase_config.sh
#
# Re-downloads/regenerates Firebase configuration files for both
# production and development flavors.
#
# This script assumes the production project is `atomico-studio-template` and
# the development project is `atomico-studio-template-dev`. If your project
# names differ, edit the variables below or the `--ios-bundle-id` /
# `--android-package-name` flags.

PROD_PROJECT_ID="atomico-studio-template"
DEV_PROJECT_ID="${PROD_PROJECT_ID}-dev"

# Navigate to the project root (where this script lives)
cd "$(dirname "$0")"

echo "Updating Firebase configs..."
echo "  Production project: $PROD_PROJECT_ID"
echo "  Development project: $DEV_PROJECT_ID"
echo ""

# Make sure flavor directories exist
mkdir -p android/app/src/production
mkdir -p android/app/src/development

# Remove any stale default-generated file so we only keep the per-flavor files
rm -f lib/firebase_options.dart
rm -f android/app/google-services.json

echo "=> Configuring production flavor..."
flutterfire configure \
  --project="$PROD_PROJECT_ID" \
  --out=lib/firebase_options_production.dart \
  --platforms=android,ios,web \
  --ios-bundle-id=com.atomicostudio.template \
  --android-package-name=com.atomicostudio.template \
  --overwrite-firebase-options \
  --yes

# Move the generated Android config into the production flavor
mv android/app/google-services.json android/app/src/production/google-services.json

# Keep a backup of the production iOS plist before we overwrite it with dev
cp ios/Runner/GoogleService-Info.plist ios/Runner/GoogleService-Info.plist.prod

echo ""
echo "=> Configuring development flavor..."
flutterfire configure \
  --project="$DEV_PROJECT_ID" \
  --out=lib/firebase_options_development.dart \
  --platforms=android,ios,web \
  --ios-bundle-id=com.atomicostudio.template.dev \
  --android-package-name=com.atomicostudio.template.dev \
  --overwrite-firebase-options \
  --yes

# Move the generated Android config into the development flavor
mv android/app/google-services.json android/app/src/development/google-services.json

# Rename the dev plist and restore the production plist
mv ios/Runner/GoogleService-Info.plist ios/Runner/GoogleService-Info-Development.plist
mv ios/Runner/GoogleService-Info.plist.prod ios/Runner/GoogleService-Info.plist

echo ""
echo "Firebase config update complete."
echo ""
echo "Generated files:"
echo "  lib/firebase_options_production.dart"
echo "  lib/firebase_options_development.dart"
echo "  android/app/src/production/google-services.json"
echo "  android/app/src/development/google-services.json"
echo "  ios/Runner/GoogleService-Info.plist"
echo "  ios/Runner/GoogleService-Info-Development.plist"
