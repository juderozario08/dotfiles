# Appended to the AUR caelestia-shell PKGBUILD by `caelestia-doctor --fix`.
#
# Work around a Qt 6.12 segfault in QHttp2Stream::handleHEADERS (crash reports
# nfb4buqcot / 3dt2ek0cot, Nov 2026): make the plugin's weather and lyrics requests
# use HTTP/1.1. Delete this file once Qt no longer crashes; the doctor then stops
# insisting on it.
#
# The marker below is checked by caelestia-doctor to tell whether the installed
# package has the patch (a plain `yay` upgrade drops it).
pkgdesc+=' [local patch: http2-off]'

# Wrap any prepare() the AUR PKGBUILD already has instead of replacing it.
if declare -F prepare >/dev/null; then
    eval "_doctor_orig_$(declare -f prepare)"
fi

prepare() {
    if declare -F _doctor_orig_prepare >/dev/null; then _doctor_orig_prepare; fi

    local src
    for src in "$srcdir"/caelestia-shell*/; do [[ -d $src/plugin ]] && break; done
    cd "$src" || return 1

    sed -i 's|^\(\s*\)QNetworkRequest request(url);|&\n\1request.setAttribute(QNetworkRequest::Http2AllowedAttribute, false);|' \
        plugin/src/Caelestia/requests.cpp
    sed -i 's|^\(\s*\)QNetworkRequest req(url);|&\n\1req.setAttribute(QNetworkRequest::Http2AllowedAttribute, false);|' \
        plugin/src/Caelestia/Services/lyrics.cpp

    # Upstream code moved: build anyway, but say so loudly.
    if ! grep -q Http2AllowedAttribute plugin/src/Caelestia/requests.cpp ||
       ! grep -q Http2AllowedAttribute plugin/src/Caelestia/Services/lyrics.cpp; then
        printf '\e[1;33m==> caelestia-doctor: HTTP/2 patch no longer applies cleanly; check system/pkg-patches/caelestia-shell.sh\e[0m\n' >&2
    fi
}
