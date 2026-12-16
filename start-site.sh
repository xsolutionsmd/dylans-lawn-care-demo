#!/bin/sh
set -eu
origin=${APP_URL:-https://demo.xsolutionsmd.com}
if [ "${APP_ENV:-}" = production ]; then
    origin=${PUBLIC_ORIGIN:-$origin}
    export ROBOTS='index, follow'
else
    export ROBOTS='noindex, nofollow'
fi
origin=${origin%/}
printf '%s\n' "$origin" | grep -Eq '^https?://[a-zA-Z0-9.-]+(:[0-9]+)?$' || exit 1
mkdir -p /tmp/site
for page in index.html robots.txt sitemap.xml; do
    sed "s|https://demo\.xsolutionsmd\.com|$origin|g" "/srv/$page" > "/tmp/site/$page"
done
if [ "${APP_ENV:-}" != production ]; then
    sed -i 's/index, follow, max-image-preview:large/noindex, nofollow/' /tmp/site/index.html
    printf 'User-agent: *\nDisallow: /\n' > /tmp/site/robots.txt
fi
exec caddy run --config /etc/caddy/Caddyfile
