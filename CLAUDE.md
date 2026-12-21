# Bulbul

## Releases : toujours à la main

Il n'y a pas de CI : le workflow GitHub qui fabriquait le `.dmg` a été supprimé, car il ne marchait jamais. N'en recrée pas.

Pour sortir une version :

1. Mets le numéro dans `VERSION`.
2. Compile en local : `bash scripts/build-mac.sh --dmg --universal` → `dist/Bulbul-<version>-universal.dmg`.
3. Crée la release avec le `.dmg` :
   `gh release create v<version> dist/Bulbul-<version>-universal.dmg --target main --title "Bulbul <version>" --latest --notes "…"`
