# Bulbul 🐥

Un petit canard en pixel art qui vit sur ton Dock, devenu une mare : il nage avec ses canetons jaunes, dort dans son nid, joue à la pelote, grimpe sur sa cabane, change de tenue selon les fêtes et peut se déguiser en saint du jour. Et à la place des miaous, il fait coin coin !

![Poses](Bulbul/poses.png)

## Installer

Télécharge le `.dmg` de la dernière version dans l'onglet [**Releases**](../../releases/latest), ouvre-le et glisse **Bulbul** dans **Applications**.

Bulbul n'est pas signé avec un compte développeur Apple : à la première ouverture, fais un clic droit sur l'app → **Ouvrir**. Si macOS refuse encore, retire la quarantaine dans le Terminal :

```bash
xattr -dr com.apple.quarantine /Applications/Bulbul.app
```

Compatible macOS 13 (Ventura) et plus, Mac Intel et Apple Silicon.

## Utiliser

- Clic droit sur le canard (ou l'icône de la barre de menus) → **🎨 Personnaliser** : plumage, yeux, accessoires, taille, lancement au démarrage.
- Le même menu propose les jeux : pelote, cache-cache, danse, chant, neige, feu d'artifice…

## Compiler

Il faut juste les outils Swift d'Apple (`xcode-select --install`).

```bash
bash scripts/build-mac.sh                       # → dist/Bulbul-darwin-arm64/Bulbul.app
bash scripts/build-mac.sh --install             # compile puis installe dans ~/Applications et lance
bash scripts/build-mac.sh --dmg --universal     # → dist/Bulbul-<version>-universal.dmg (tous les Mac)
```

Planches d'aperçu (dessinées par le même code que le canard) :

```bash
dist/Bulbul-darwin-*/Bulbul.app/Contents/MacOS/Bulbul --poses poses.png   # aussi --coats, --accs, --saints, --icon, --room
```

## Publier une nouvelle version

Tout se fait à la main, il n'y a pas de CI. Augmente le numéro dans `VERSION`, compile le `.dmg` universel, puis crée la Release `v<VERSION>` en joignant le `.dmg` :

```bash
bash scripts/build-mac.sh --dmg --universal
gh release create v<VERSION> dist/Bulbul-<VERSION>-universal.dmg --target main --title "Bulbul <VERSION>" --latest
```
