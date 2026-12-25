#!/usr/bin/env bash
# Writes the nginx map from host names to cache names. Same output format as upstream's 15_generate_maps.sh.
# Runs during the build.
set -euo pipefail

domains="$1"

echo 'map "$http_user_agent£££$http_host" $cacheidentifier {'
echo '    default $http_host;'
echo '    ~Valve\/Steam\ HTTP\ Client\ 1\.0£££.* steam;'
jq -r '.cache_domains[] | .name as $name | .domain_files[] | "\($name) \(.)"' "${domains}/cache_domains.json" |
  while read -r name file; do
    sed -e 's/#.*//' -e 's/[[:space:]]//g' -e '/^$/d' -e 's/\./\\./g' -e 's/\*/.*/g' \
      -e "s/.*/    ~.*£££.*?& ${name};/" "${domains}/${file}"
  done
echo '}'
