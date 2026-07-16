#!/bin/bash
# ==============================================
# Script d'automatisation - Service WEB (Apache)
# Installation + Configuration de 2 VirtualHosts (par port)
# ==============================================

set -e  # arrête le script si une commande échoue

echo ">>> Mise à jour des paquets..."
sudo apt update -y

echo ">>> Installation d'Apache..."
sudo apt install -y apache2

echo ">>> Création des répertoires des sites..."
sudo mkdir -p /var/www/site1
sudo mkdir -p /var/www/site2

echo ">>> Création des pages d'accueil..."
echo "<html><body><h1>Site 1 - Port 8080</h1><p>ServiceWeb - VirtualHost 1</p></body></html>" | sudo tee /var/www/site1/index.html > /dev/null
echo "<html><body><h1>Site 2 - Port 8081</h1><p>ServiceWeb - VirtualHost 2</p></body></html>" | sudo tee /var/www/site2/index.html > /dev/null

echo ">>> Ajout des ports d'écoute dans ports.conf..."
if ! grep -q "Listen 8080" /etc/apache2/ports.conf; then
    echo "Listen 8080" | sudo tee -a /etc/apache2/ports.conf > /dev/null
fi
if ! grep -q "Listen 8081" /etc/apache2/ports.conf; then
    echo "Listen 8081" | sudo tee -a /etc/apache2/ports.conf > /dev/null
fi

echo ">>> Création du VirtualHost 1 (port 8080)..."
cat <<EOF | sudo tee /etc/apache2/sites-available/site1.conf > /dev/null
<VirtualHost *:8080>
    DocumentRoot /var/www/site1
    ServerName serviceweb-site1
    ErrorLog \${APACHE_LOG_DIR}/site1_error.log
    CustomLog \${APACHE_LOG_DIR}/site1_access.log combined
</VirtualHost>
EOF

echo ">>> Création du VirtualHost 2 (port 8081)..."
cat <<EOF | sudo tee /etc/apache2/sites-available/site2.conf > /dev/null
<VirtualHost *:8081>
    DocumentRoot /var/www/site2
    ServerName serviceweb-site2
    ErrorLog \${APACHE_LOG_DIR}/site2_error.log
    CustomLog \${APACHE_LOG_DIR}/site2_access.log combined
</VirtualHost>
EOF

echo ">>> Activation des sites..."
sudo a2ensite site1.conf
sudo a2ensite site2.conf

echo ">>> Désactivation du site par défaut (optionnel)..."
sudo a2dissite 000-default.conf || true

echo ">>> Vérification de la configuration Apache..."
sudo apache2ctl configtest

echo ">>> Ouverture des ports dans le pare-feu (si actif)..."
if sudo ufw status | grep -q "Status: active"; then
    sudo ufw allow 8080
    sudo ufw allow 8081
fi

echo ">>> Redémarrage d'Apache..."
sudo systemctl restart apache2
sudo systemctl enable apache2

echo ">>> Terminé ! Sites disponibles sur :"
echo "    http://<IP_SERVEUR>:8080"
echo "    http://<IP_SERVEUR>:8081"
