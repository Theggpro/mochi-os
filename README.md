# 🍡 Mochi OS

> tout doux, base arch

Mochi OS est une distribution Linux basée sur **Arch** : une clé USB d'installation
(compatible **Ventoy**) qui installe Mochi OS sur un PC. Bureau KDE Plasma cozy
et pastel, couleurs Catppuccin Mocha avec accent **rose**, prêt pour le **gaming** (NVIDIA)
et le **dev**.

```
        .-~~~~~~~~~~-.
      .'              '.
     /    ●        ●    \
    |   ~~    ω     ~~   |
     \                  /
      '-..__________..-'
```

## Ce que tu obtiens

| | |
|---|---|
| **Bureau** | KDE Plasma 6, schéma de couleurs « Mochi OS », icônes Papirus avec dossiers roses, curseur Catppuccin rose, polices Inter + JetBrains Mono Nerd, fenêtres « wobbly » et flou |
| **Fond d'écran** | Trois mochis (rose, lavande, matcha) sous un ciel étoilé, en 4K, aussi sur l'écran de verrouillage et de connexion |
| **Terminal** | kitty transparent, shell fish, prompt starship en pastilles pastel, fastfetch avec le logo mochi |
| **Gaming** | Steam, Lutris, Heroic (Epic/GOG), gamemode, MangoHud aux couleurs Mochi, gamescope, ProtonUp-Qt, Wine, Discord |
| **NVIDIA** | Driver `nvidia-open`, Vulkan 32/64 bits, mise en veille propre, modeset pour Wayland |
| **Dev** | VS Code, neovim, git + GitHub CLI, lazygit, Node, Python, Rust, Go, Docker |
| **Petit outil** | la commande `mochi` (`mochi theme`, `mochi maj`, `mochi info`) |

## La clé d'installation

### 1. Construire l'ISO

L'ISO se construit sous Arch Linux. Trois façons, au choix :

**A. Sur GitHub (rien à installer sur ton PC)**
1. Crée un dépôt GitHub et envoie-y ce dossier
2. Onglet **Actions** → **Construire l'ISO** → **Run workflow**
3. Environ 10 minutes plus tard, l'ISO est publiée dans **Releases** (colonne de droite du dépôt) :
   un seul fichier, `mochi-os-installer.iso`, à télécharger directement.
   Le lien ne change jamais : `https://github.com/<toi>/mochi-os/releases/latest/download/mochi-os-installer.iso`

Chaque envoi sur la branche `main` reconstruit l'ISO et remplace la précédente.

**B. Sur un de tes PC sous Arch Linux**
```bash
bash build.sh
```

**C. Sous Windows avec WSL**
```powershell
wsl --install -d archlinux
```
Puis, dans le terminal Arch qui s'ouvre :
```bash
cd /mnt/c/chemin/vers/mochi-os
bash build.sh
```

L'ISO arrive dans `out/mochi-os-installer-AAAA.MM.JJ-x86_64.iso` (environ 1 Go).
Elle ne contient que l'installeur : le bureau, les pilotes et les logiciels sont téléchargés
pendant l'installation, donc le PC installé est toujours à jour.

### 2. La mettre sur une clé USB

- **Ventoy** (conseillé) : installe Ventoy sur la clé une fois, puis copie juste le fichier `.iso`
  dessus. Pratique pour tester sur plein de PC, et tu peux garder d'autres ISO à côté.
- **Rufus** : choisis le mode **DD** quand il le demande.
- **balenaEtcher** : marche tel quel.

### 3. Démarrer et installer

1. Démarre le PC sur la clé (touche F12, F11, F8 ou Échap selon la marque)
2. Choisis **Installer Mochi OS**. Si l'écran reste noir, redémarre et prends
   **mode compatibilité graphique**
3. L'installeur s'ouvre tout seul, en mode texte (clavier AZERTY). Flèches + Entrée pour choisir
4. Internet : branche un câble, ou choisis **Me connecter au wifi** quand il le propose
5. Réponds aux questions : disque, utilisateur, mot de passe, clavier, gaming/dev
6. Tape `EFFACER` pour confirmer, puis attends 20 à 40 minutes
7. Retire la clé, redémarre : c'est Mochi OS 🍡

> ⚠️ L'installeur **efface entièrement** le disque choisi. Pas de double démarrage avec Windows
> pour l'instant. Il prend en charge les PC UEFI et les vieux PC en BIOS.
> Le journal de l'installation est dans `/var/log/mochi-installer.log`.
> Si tu quittes l'installeur, tu arrives sur une console : `mochi-installer` le relance,
> `nmtui` règle le wifi, `poweroff` éteint.

### Comment c'est fait

| Dossier | Rôle |
|---|---|
| `iso/` | profil archiso : paquets de la clé, menus de démarrage, lancement auto de l'installeur |
| `iso/airootfs/usr/local/bin/mochi-installer` | l'installeur (partitionne, installe la base, GRUB, puis lance `install.sh`) |
| `branding/` | nom du système (`os-release`), image du menu de démarrage |
| `build.sh` | assemble le profil et lance `mkarchiso` |
| `.github/workflows/build-iso.yml` | construction automatique sur GitHub |

La partie démarrage (`iso/syslinux`, `iso/grub`, `iso/efiboot`) vient du profil `releng`
d'[archiso](https://gitlab.archlinux.org/archlinux/archiso) (v92), adaptée pour Mochi OS.

## Installer le thème sur une Arch existante

Pas besoin de l'ISO si tu as déjà Arch : `install.sh` transforme une Arch en Mochi OS.

### 1. Installer Arch

Le plus simple, c'est **archinstall** depuis l'ISO officielle d'Arch (archlinux.org/download) :

1. Démarre sur la clé USB d'Arch, connecte-toi à internet (`iwctl` en wifi)
2. Tape `archinstall`
3. Choix conseillés :
   - **Profile** → `Desktop` → `KDE Plasma` (ou `Minimal`, le script installe Plasma de toute façon)
   - **Graphics driver** → `Nvidia (open kernel module…)`
   - **Network** → `NetworkManager`
   - **Audio** → `Pipewire`
   - **User account** → crée ton utilisateur avec les droits **sudo**
4. Installe, redémarre, connecte-toi

> EndeavourOS marche aussi : c'est une Arch avec un installeur graphique.

### 2. Récupérer Mochi OS

Copie le dossier `mochi-os` sur une clé USB, ou mets-le sur GitHub et clone-le :

```bash
git clone https://github.com/<toi>/mochi-os.git
cd mochi-os
```

### 3. Lancer l'installeur

```bash
chmod +x install.sh
./install.sh
```

Il demande ton mot de passe sudo, puis installe tout. Quand pacman pose une question,
**Entrée** suffit (le choix par défaut est le bon). Redémarre à la fin et c'est prêt.

Pour voir ce qu'il ferait sans rien toucher :

```bash
./install.sh --dry-run
```

### Options

| Option | Effet |
|---|---|
| `--sans-gaming` | pas de Steam, Lutris, MangoHud… |
| `--sans-dev` | pas d'outils de dev |
| `--sans-gpu` | ne touche pas aux drivers graphiques |
| `--theme-seulement` | pose seulement les configs et le thème, sans installer de paquet |
| `--dry-run` | affiche ce qui serait fait, sans rien faire |
| `-y`, `--oui` | aucune question |

Le script peut être **relancé sans risque** : il ne réinstalle pas ce qui est déjà là.

## Astuces gaming

- **Steam** : Paramètres → Compatibilité → coche « Activer Steam Play pour tous les titres »
- **Options de lancement** d'un jeu Steam pour gamemode + l'overlay MangoHud :
  ```
  gamemoderun mangohud %command%
  ```
- Dans le terminal : `jeu <commande>` lance n'importe quoi avec gamemode + MangoHud
- **MangoHud** : `Shift droit + F12` pour l'afficher ou le cacher
- **ProtonUp-Qt** installe Proton-GE (souvent mieux pour les jeux récalcitrants)

## NVIDIA : anciennes cartes

Le driver moderne (`nvidia-open`) gère les **GTX 16xx, RTX 20xx et plus récentes**.
Si tu as une GTX 10xx, 9xx ou plus ancienne, le script te prévient et saute cette étape.
Installe alors le driver legacy depuis l'AUR (regarde la page « NVIDIA » du wiki Arch
pour le nom exact correspondant à ta carte), puis relance :

```bash
./install.sh --sans-gpu
```

## Personnaliser

| Fichier | Rôle |
|---|---|
| `kde/MochiOS.colors` | couleurs du bureau |
| `config/kitty/kitty.conf` | terminal |
| `config/starship.toml` | prompt |
| `config/fastfetch/` | fiche système + logo ASCII |
| `config/MangoHud/MangoHud.conf` | overlay en jeu |
| `wallpapers/mochi.svg` | fond d'écran (modifiable dans Inkscape) |
| `packages/*.txt` | listes de paquets (une ligne = un paquet) |

Après une modif : `./install.sh --theme-seulement`, puis `mochi theme`.

Envie d'une autre couleur d'accent ? Remplace `245,194,231` (rose) dans
`kde/MochiOS.colors` et `#F5C2E7` dans les autres fichiers par la couleur Catppuccin
de ton choix : mauve `#CBA6F7`, pêche `#FAB387`, menthe `#94E2D5`…

## Revenir en arrière

- Tes anciennes configs sont dans `~/.mochi-backup/<date>/`
- Ton `pacman.conf` d'origine est dans `/etc/pacman.conf.avant-mochi`
- Thème : Paramètres système → Thème global → Breeze

---

Palette : [Catppuccin](https://catppuccin.com) Mocha · fait avec amour et beaucoup de mochis 🍡
