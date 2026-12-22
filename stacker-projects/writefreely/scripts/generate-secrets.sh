#!/bin/bash
set -e

# `sed -i` is not portable: BSD sed (macOS) wants the backup suffix as a
# separate argument, GNU sed (Linux) takes it attached or not at all, and each
# rejects the other's form. `sed -i '' ...` worked on a laptop and died on
# every server with
#     sed: can't read s|...|: No such file or directory
# so the secrets were silently never generated. Decide once, here.
if sed --version >/dev/null 2>&1; then
  sed_inplace() { sed -i "$@"; }      # GNU sed, Linux
else
  sed_inplace() { sed -i '' "$@"; }   # BSD sed, macOS
fi
ENV_FILE=".env"

generate_if_empty() {
  local key="$1"
  local value
  value=$(openssl rand -hex 32)
  if grep -q "^${key}=" "$ENV_FILE" 2>/dev/null; then
    local existing
    existing=$(grep "^${key}=" "$ENV_FILE" | cut -d'=' -f2-)
    if [ -n "$existing" ] && [ "$existing" != "" ]; then
      return
    fi
  fi
  if grep -q "^${key}=" "$ENV_FILE" 2>/dev/null; then
    sed_inplace "s|^${key}=.*|${key}=${value}|" "$ENV_FILE"
  else
    echo "${key}=${value}" >> "$ENV_FILE"
  fi
  echo "Generated: ${key}"
}

generate_if_empty "JWT_SECRET"
generate_if_empty "DB_PASSWORD"
generate_if_empty "SECRET_KEY"
generate_if_empty "SECRET_KEY_BASE"
generate_if_empty "SESSION_SECRET"
generate_if_empty "APP_SECRET"
generate_if_empty "NEXTAUTH_SECRET"
generate_if_empty "ADMIN_PASSWORD"

# Compose the WriteFreely config from .env (the public image has no env-based
# config and no entrypoint — see BUGS.md; regenerated every run so secret
# rotation always lands in the config).
db_pass=$(grep "^DB_PASSWORD=" "$ENV_FILE" | cut -d'=' -f2-)
wf_host=$(grep "^WF_HOST=" "$ENV_FILE" 2>/dev/null | cut -d'=' -f2-)
wf_host=${wf_host:-blog.example.com}
cat > config.ini << CFGEOF
[server]
hidden_host          = 
port                 = 8080
bind                 = 0.0.0.0
tls_cert_path        = 
tls_key_path         = 
autocert             = false
templates_parent_dir = 
static_parent_dir    = 
pages_parent_dir     = 
keys_parent_dir      = /data
hash_seed            = 
gopher_port          = 0

[database]
type     = mysql
filename = 
username = writefreely
password = ${db_pass}
database = writefreely
host     = mysql
port     = 3306
tls      = false

[app]
site_name             = 
site_description      = 
host                  = http://${wf_host}:8080
theme                 = write
editor                = 
disable_js            = false
webfonts              = true
landing               = 
simple_nav            = false
wf_modesty            = false
chorus                = false
forest                = false
disable_drafts        = false
single_user           = true
CFGEOF
echo "Generated: config.ini"
