#!/usr/bin/env bash
# Bumps a cask to the latest upstream release.
# Usage: bump-cask.sh <cask-token> github <owner/repo> <asset-name>
#        ("{version}" in the asset name stands for the release version)
#        bump-cask.sh <cask-token> github-multi <owner/repo> <asset-name>
#        (the newest release that has the asset, for a repository that also
#        releases other products; "{version}" as above)
#        bump-cask.sh <cask-token> github-pre <owner/repo> <asset-name>
#        (the newest release, pre-releases included; "{version}" in the asset
#        name stands for the asset's own version, and the cask version is
#        "<asset version>,<tag without the v>")
#        bump-cask.sh <cask-token> github-archive <owner/repo>
#        (the source tarball of the latest release's tag)
#        bump-cask.sh <cask-token> verfile <version-url> <download-url>
#        bump-cask.sh <cask-token> index <listing-url> <file-name>
#        ("{version}" in the file name stands for the version; the highest
#        one linked from the directory listing wins)
#        bump-cask.sh <cask-token> sparkle <appcast-url> <download-url>
#        ("{version}" in the download URL stands for the version; the highest
#        short version string in the appcast wins)
# Requires GH_TOKEN (github source) and RUNNER_TEMP.
set -euo pipefail

token=$1 source=$2
cask=Casks/$token.rb

# Upstream not being ready (asset not uploaded yet, bot challenge instead of
# the file) is retried on the next run rather than failing the job.
skip() {
  echo "::warning::$token: $1, retrying on the next run"
  exit 0
}

case $source in
  github)
    repo=$3
    release=$(gh release view -R "$repo" --json tagName,assets)
    tag=$(jq -r .tagName <<<"$release")
    version=${tag#v}
    asset=${4//\{version\}/$version}
    url=https://github.com/$repo/releases/download/$tag/$asset
    jq -e --arg a "$asset" '.assets[] | select(.name == $a)' <<<"$release" >/dev/null ||
      skip "$tag has no $asset yet"
    ;;
  github-multi)
    repo=$3
    releases=$(gh api "repos/$repo/releases?per_page=50")
    tag=$(jq -r --arg a "$4" '
      map(select((.draft or .prerelease) | not)) | sort_by(.published_at) | reverse
      | map(select((.tag_name | ltrimstr("v")) as $v
          | ($a | split("{version}") | join($v)) as $name
          | any(.assets[]; .name == $name)))
      | first.tag_name // empty' <<<"$releases")
    [[ -n $tag ]] || skip "$repo has no release with $4 yet"
    version=${tag#v}
    url=https://github.com/$repo/releases/download/$tag/${4//\{version\}/$version}
    ;;
  github-pre)
    repo=$3
    release=$(gh api "repos/$repo/releases" \
      --jq 'map(select(.draft | not)) | max_by(.published_at) // empty')
    [[ -n $release ]] || skip "$repo has no releases yet"
    tag=$(jq -r .tag_name <<<"$release")
    prefix=${4%%\{version\}*} suffix=${4#*\{version\}}
    # Of several matching assets, the shortest name is the plain build.
    asset=$(jq -r --arg p "$prefix" --arg s "$suffix" '
      [.assets[].name | select(startswith($p) and endswith($s))]
      | sort_by(length) | first // empty' <<<"$release")
    [[ -n $asset ]] || skip "$tag has no $4 yet"
    version=${asset#"$prefix"}
    version=${version%"$suffix"},${tag#v}
    url=https://github.com/$repo/releases/download/$tag/$asset
    ;;
  github-archive)
    repo=$3
    tag=$(gh release view -R "$repo" --json tagName --jq .tagName)
    version=${tag#v}
    url=https://github.com/$repo/archive/refs/tags/$tag.tar.gz
    ;;
  verfile)
    url=$4
    version=$(curl -fsSL --retry 3 "$3" | head -c 64 | tr -d '[:space:]') ||
      skip "version file is unavailable"
    ;;
  index)
    prefix=${4%%\{version\}*} suffix=${4#*\{version\}}
    page=$(curl -fsSL --retry 3 "$3") || skip "listing is unavailable"
    version=$(grep -o 'href="[^"]*"' <<<"$page" | cut -d'"' -f2 |
      while read -r name; do
        [[ $name == "$prefix"*"$suffix" ]] || continue
        name=${name#"$prefix"}
        echo "${name%"$suffix"}"
      done | sort -V | tail -n 1) || true
    url=${3%/}/$prefix$version$suffix
    ;;
  sparkle)
    feed=$(curl -fsSL --retry 3 "$3") || skip "appcast is unavailable"
    version=$(grep -o '<sparkle:shortVersionString>[^<]*' <<<"$feed" |
      cut -d'>' -f2 | sort -V | tail -n 1) || true
    url=${4//\{version\}/$version}
    ;;
  *)
    echo "::error::Unknown source: $source"
    exit 1
    ;;
esac

[[ $version =~ ^[0-9]+(\.[0-9]+)*([a-z]+[0-9]+)?(,[0-9A-Za-z.-]+)?$ ]] ||
  skip "unexpected version '${version:0:32}'"

current=$(sed -n 's/^  version "\(.*\)"$/\1/p' "$cask")
if [[ $version == "$current" ]]; then
  echo "Already at $current"
  exit 0
fi

file=$RUNNER_TEMP/$token.download
curl -fsSL --retry 3 -o "$file" "$url" || skip "download failed"
# A disk image ends with a 512-byte trailer that starts with "koly".
if [[ $url == *.dmg && $(tail -c 512 "$file" | head -c 4) != koly ]]; then
  skip "download is not a disk image"
fi
# A zip archive starts with "PK".
if [[ $url == *.zip && $(head -c 2 "$file") != PK ]]; then
  skip "download is not a zip archive"
fi
sha=$(sha256sum "$file" | cut -d' ' -f1)

sed -i \
  -e "s/^  version \".*\"$/  version \"$version\"/" \
  -e "s/^  sha256 \".*\"$/  sha256 \"$sha\"/" \
  "$cask"

git config user.name "github-actions[bot]"
git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
git commit -am "$token $version"
git pull --rebase
git push
