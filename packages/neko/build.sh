TERMUX_PKG_HOMEPAGE="https://nekovm.org"
TERMUX_PKG_DESCRIPTION="The Neko VM Language"
TERMUX_PKG_LICENSE="MIT"
TERMUX_PKG_MAINTAINER="@CosmyBeyondStars"
TERMUX_PKG_VERSION="2.4.1"
TERMUX_PKG_SRCURL="https://github.com/HaxeFoundation/neko/archive/refs/tags/v${TERMUX_PKG_VERSION//./-}.tar.gz"
TERMUX_PKG_SHA256=702282028190dffa2078b00cca515b8e2ba889186a221df2226d2b6deb3ffaca
TERMUX_PKG_AUTO_UPDATE=true
# Haxe has no 32-bit support as OCaml is also not supported.
TERMUX_PKG_EXCLUDED_ARCHES="arm, i686"
TERMUX_PKG_DEPENDS="gtk3, mbedtls, openssl, pcre2, zlib"
TERMUX_PKG_EXTRA_CONFIGURE_ARGS="
-DWITH_MYSQL=OFF
-DWITH_SQLITE=OFF
"
