#!/bin/bash
set -euo pipefail

# Usage: ./install_cf.sh domain.com

# --- CONFIGURATION ---
cf_api_email="<cf_api_email>"
cf_api_key="<cf_api_key>"

# --- ARGUMENT VALIDATION ---
if [ "$#" -ne 1 ]; then
    echo "Usage: $0 domain"
    exit 1
fi

domain="$1"
domain_path="/home/$domain/public_html"

script_dir="$( cd -- "$(dirname "$0")" >/dev/null 2>&1 ; pwd -P )"
cloudflare_zip="$script_dir/cloudflare.4.12.8.zip"

# --- FUNCTIONS ---
install_cloudflare() {
    if [ ! -d "$domain_path" ]; then
        echo "❌ Error: Directory $domain_path does not exist."
        exit 1
    fi

    if [ ! -f "$cloudflare_zip" ]; then
        echo "❌ Error: Cloudflare zip file $cloudflare_zip not found."
        exit 1
    fi

    cd "$domain_path" || { echo "❌ Cannot change directory to $domain_path"; exit 1; }

    echo "🔄 Installing Cloudflare plugin for $domain..."
    wp --allow-root plugin delete cloudflare || true
    wp --allow-root plugin install "$cloudflare_zip" --activate

    local owner_group
    owner_group=$(stat -c "%U:%G" "$domain_path")
    sudo chown -R "$owner_group" "$domain_path/wp-content/plugins/cloudflare"

    echo "✅ Cloudflare plugin installed and activated."

    echo "⚙️ Configuring Cloudflare settings..."
    wp --allow-root option update cloudflare_api_key "$cf_api_key"
    wp --allow-root option update cloudflare_api_email "$cf_api_email"

    echo "🎉 Setup completed for $domain."
}

# --- MAIN ---
install_cloudflare
