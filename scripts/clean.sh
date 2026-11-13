# Remove orphaned dependencies
orphans=$(pacman -Qtdq)
[ -z "$orphans" ] || sudo pacman -Rns $orphans

# Clean package cache, retaining 3 versions
sudo paccache -r

# Remove uninstalled package cache entries
sudo paccache -ruk0
