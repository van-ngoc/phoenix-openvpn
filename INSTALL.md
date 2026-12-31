# Installation sur Debian 13

1. Installez Phoenix-Lang depuis le [dépôt indiqué](https://github.com/van-ngoc/phoenix-lang). L'installateur officiel proposé est `curl -fsSL https://raw.githubusercontent.com/van-ngoc/phoenix-lang/main/install.sh | sh`. Vérifiez ensuite `phxc --version`.
2. Installez `zenity`, `network-manager` et le [client OpenVPN 3 Linux officiel](https://openvpn.net/community-docs/openvpn-client-for-linux/). Vérifiez `openvpn3 version`. Les boutons de coupure et de restauration du réseau requièrent un NetworkManager opérationnel et les droits locaux appropriés.
3. Dans ce dossier, lancez `./tests/run.sh` puis `./install.sh`. L'entrée **Phoenix OpenVPN** apparaît dans le menu des applications X11 ou Wayland. L'installation compile un exécutable ELF natif avec `phxc build app.phx --prod`.

L'exécutable dépend des bibliothèques système OpenSSL, GLFW et OpenGL présentes sur la machine de compilation. Pour distribuer à d'autres machines Debian 13, construisez et testez l'exécutable sur Debian 13, puis vérifiez ses dépendances avec `ldd ~/.local/share/phoenix-openvpn/phoenix-openvpn`.

Pour désinstaller l'interface : `./uninstall.sh`. Les données locales sont conservées. Pour les effacer aussi : `./uninstall.sh --purge`. Les profils et sessions stockés par OpenVPN 3 restent sous le contrôle du client officiel.
