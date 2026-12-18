# Installs the ccache release pinned in versions.json (checked against its SHA-256) and points it at the
# job's cache folder, which the workflow restores before the build and saves after it.
$ErrorActionPreference = 'Stop'
$name = "ccache-$env:CCACHE_VERSION-windows-x86_64"
$zip = "$env:RUNNER_TEMP\$name.zip"
curl.exe -sSfL -o $zip "https://github.com/ccache/ccache/releases/download/v$env:CCACHE_VERSION/$name.zip"
if ($LASTEXITCODE -ne 0) { throw "ccache download failed" }
$hash = (Get-FileHash $zip -Algorithm SHA256).Hash.ToLower()
if ($hash -ne $env:CCACHE_SHA256) { throw "ccache checksum mismatch: got $hash, expected $env:CCACHE_SHA256" }
Expand-Archive $zip -DestinationPath "$env:RUNNER_TEMP\ccache"
$exe = Get-ChildItem "$env:RUNNER_TEMP\ccache" -Recurse -Filter ccache.exe | Select-Object -First 1
if (-not $exe) { throw "ccache.exe not found in $name.zip" }
$exe.DirectoryName | Out-File -FilePath $env:GITHUB_PATH -Encoding utf8 -Append
"CCACHE_DIR=$env:GITHUB_WORKSPACE\.ccache" | Out-File -FilePath $env:GITHUB_ENV -Encoding utf8 -Append
"CCACHE_BASEDIR=$env:GITHUB_WORKSPACE" | Out-File -FilePath $env:GITHUB_ENV -Encoding utf8 -Append
(& $exe.FullName --version)[0]
$global:LASTEXITCODE = 0
