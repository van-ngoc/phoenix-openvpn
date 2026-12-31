# Phoenix OpenVPN

Application de bureau écrite en [Phoenix-Lang](https://github.com/van-ngoc/phoenix-lang) pour gérer un client [OpenVPN 3 Linux](https://github.com/OpenVPN/openvpn3-linux/blob/master/QUICK-START.md) sur Debian 13. L'interface utilise les composants `phxc/Engine`. `phxc build --prod` produit un exécutable ELF avec la machine virtuelle embarquée. La connexion VPN reste assurée par le client OpenVPN 3 officiel.

## Fonctions

- **Tableau de bord** : état de la session (« connecté » uniquement si OpenVPN 3 indique `Client connected`), connexion, pause, reprise et déconnexion. Débits descendants, montants et total calculés chaque seconde depuis les interfaces `tun` et `tap`, avec courbes et jauges.
- **Profils VPN** : sélection de fichier, saisie de chemin, import persistant, recherche automatique dans `~/Documents`, `~/Downloads` et `~/.config/phoenix-openvpn` (trois niveaux maximum, trente résultats), liste cliquable et défilement. Les profils copiés sont stockés avec des permissions privées. Un nom basé sur l'empreinte SHA-256 du fichier évite les collisions d'import courantes. La validation effective du profil est faite par OpenVPN 3 lors de l'import.
- **Réseau** : trois modes d'audit définis ci-dessous, état NetworkManager, indication de connectivité fournie par NetworkManager et commandes pour couper ou rétablir son réseau. La coupure demande une confirmation.
- **Aide** : guide local, recherche de texte dans ce README et journal de la dernière commande.

| Mode | Vérification supplémentaire | Effet si elle échoue |
| --- | --- | --- |
| Basique | État de la session OpenVPN 3 | Aucun |
| Moyen | Route IPv4 vers Internet via une interface `tun` ou `tap` | Alerte « Route hors VPN » |
| Strict | Vérification du mode moyen, plus absence de route IPv6 hors VPN | Alerte « Route hors VPN » |

Ces modes **surveillent** le routage ; ils ne changent pas la configuration du serveur, ne vérifient pas les DNS et ne constituent pas un kill switch. Le bouton « Couper Internet » exécute `nmcli networking off` et peut également couper le VPN. « Rétablir Internet » exécute `nmcli networking on`. Ces commandes n'agissent que sur les connexions gérées par NetworkManager.

## Installation et vérification

Voir [INSTALL.md](INSTALL.md). Test du backend avec des commandes simulées : `./tests/run.sh`. Compilation manuelle : `phxc --check app.phx` puis `phxc build app.phx --prod --output ./phoenix-openvpn`.

## Arborescence

```text
.
├── app.phx                     État de l'application et pages
├── backend.phx                 Actions OpenVPN 3, profils et réseau
├── frontend.phx                Composants du tableau de bord
├── Engine/                     Modules UI Phoenix-Lang utilisés
│   ├── Charts.phx
│   ├── DesignSystem.phx
│   ├── Icons.phx
│   ├── StatusPillUI.phx
│   ├── Typography.phx
│   └── UIComponents.phx
├── tests/
│   ├── backend_test.phx        Parcours fonctionnel simulé
│   └── run.sh                  Environnement de test local
├── .gitignore                  Fichiers generes ignores
├── install.sh                  Build ELF et installation utilisateur
├── launch.sh                   Lanceur du binaire
├── uninstall.sh                Désinstallation utilisateur
├── phoenix-openvpn.desktop     Entrée de menu
├── INSTALL.md
└── README.md
```

Les fichiers d'exécution sont créés dans `${XDG_STATE_HOME:-~/.local/state}/phoenix-openvpn/state/`. Ils incluent des copies de profils `.ovpn`, les sélections et les journaux ; le dossier est limité à l'utilisateur. `./uninstall.sh` conserve ces données locales ; `./uninstall.sh --purge` les supprime. Les profils déjà importés dans OpenVPN 3 ne sont jamais supprimés par ces scripts.

## Limites de production

Un proxy HTTP ou SOCKS n'est pas un profil `.ovpn` ; la recherche porte sur les fichiers locaux, comme demandé. La recherche d'aide est une recherche textuelle locale, pas un système RAG génératif. TurboQuant, q4/q6/q8/f16/f32 et le multiplexage ne sont pas des mécanismes de débit OpenVPN 3 et ne sont pas appliqués au trafic VPN. Les débits regroupent toutes les interfaces `tun` et `tap` visibles, pas uniquement la session sélectionnée. L'application n'a pas été validée contre un serveur VPN réel dans cet environnement, car `openvpn3` n'y est pas installé.
