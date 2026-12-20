TERMUX_PKG_HOMEPAGE="https://pipewire.org/"
TERMUX_PKG_DESCRIPTION="A server and user space API to deal with multimedia pipelines"
TERMUX_PKG_LICENSE="MIT, LGPL-2.1, LGPL-3.0, GPL-2.0"
TERMUX_PKG_LICENSE_FILE="COPYING, LICENSE"
TERMUX_PKG_MAINTAINER="@termux"
TERMUX_PKG_VERSION="1.6.12"
TERMUX_PKG_SRCURL="https://gitlab.freedesktop.org/pipewire/pipewire/-/archive/${TERMUX_PKG_VERSION}/pipewire-${TERMUX_PKG_VERSION}.tar.bz2"
TERMUX_PKG_SHA256=21f8e48f8cd0eaf9ade514c5088c267317d2e99c947277841a8480e721147e23
TERMUX_PKG_AUTO_UPDATE=true
TERMUX_PKG_DEPENDS="ffmpeg, glib, libc++, lua54, libopus, libsndfile, libwebrtc-audio-processing, lilv, ncurses, openssl, pulseaudio, readline"

# 'media-session' session-managers is disabled as it requires alsa.
# Since we are building without x11, dbus is disabled.
TERMUX_PKG_EXTRA_CONFIGURE_ARGS="
-Dgstreamer=disabled
-Dgstreamer-device-provider=disabled
-Dtests=disabled
-Dexamples=disabled
-Dpipewire-alsa=disabled
-Dalsa=disabled
-Dpipewire-jack=disabled
-Djack=disabled
-Ddbus=disabled
-Dsession-managers=['wireplumber']
-Dffmpeg=enabled
-Dwireplumber:system-lua=true
-Dwireplumber:system-lua-version=54
"

termux_step_pre_configure() {
	termux_setup_glib_cross_pkg_config_wrapper

	sed -i "s/'-Werror=strict-prototypes',//" "${TERMUX_PKG_SRCDIR}/meson.build"
	CFLAGS+=" -Dindex=strchr -Drindex=strrchr"
	sed "s|@TERMUX_PKG_BUILDER_DIR@|${TERMUX_PKG_BUILDER_DIR}|g" \
		"${TERMUX_PKG_BUILDER_DIR}"/reallocarray.diff | patch -p1

	for mod in module-sles-sink.c module-sles-source.c; do
		cp "${TERMUX_PKG_BUILDER_DIR}/${mod}" "${TERMUX_PKG_SRCDIR}/src/modules/${mod}"
	done
	cat >> "${TERMUX_PKG_SRCDIR}/src/modules/meson.build" <<'EOF'

sles_dep = meson.get_compiler('c').find_library('OpenSLES', required : true)
foreach sles_mod : ['sles-sink', 'sles-source']
  shared_library('pipewire-module-' + sles_mod,
    [ 'module-' + sles_mod + '.c' ],
    include_directories : [configinc],
    install : true,
    install_dir : modules_install_dir,
    install_rpath : modules_install_dir,
    dependencies : [pipewire_dep, sles_dep],
  )
endforeach
EOF
}

termux_step_post_make_install() {
	mkdir -p "${TERMUX_PREFIX}/share/pipewire/pipewire.conf.d"
	cat > "${TERMUX_PREFIX}/share/pipewire/pipewire.conf.d/99-sles.conf" <<'EOF'
context.modules = [
    { name = libpipewire-module-sles-sink
      args = {
          node.name = "sles_output"
          node.description = "OpenSL ES Audio Sink"
          audio.format = "S16LE"
          audio.rate = 48000
          audio.channels = 2
          sles.buffers = 5
      }
      flags = [ ifexists nofail ]
    }
    { name = libpipewire-module-sles-source
      args = {
          node.name = "sles_input"
          node.description = "OpenSL ES Audio Source"
          audio.format = "S16LE"
          audio.rate = 48000
          audio.channels = 1
          sles.buffers = 5
      }
      flags = [ ifexists nofail ]
    }
]
EOF
}
