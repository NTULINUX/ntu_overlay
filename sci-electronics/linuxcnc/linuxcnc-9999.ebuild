# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

# FIXME: Documentation install directory (upstream bug?)

EAPI=8

PYTHON_COMPAT=( python3_{12..14} )

inherit check-reqs desktop flag-o-matic git-r3 linux-info python-single-r1 python-utils-r1 xdg-utils

DESCRIPTION="An open source CNC machine controller"
HOMEPAGE="https://www.linuxcnc.org/"
EGIT_REPO_URI="https://github.com/LinuxCNC/linuxcnc.git"

LICENSE="GPL-2"
SLOT="0"
KEYWORDS="~amd64"

IUSE="minimal qtpyvcp-deps"
REQUIRED_USE="${PYTHON_REQUIRED_USE}"

RDEPEND="
	${PYTHON_DEPS}
	$(python_gen_impl_dep 'tk(+)')
	$(python_gen_cond_dep '
		dev-libs/boost[python,${PYTHON_USEDEP}]
		dev-python/numpy[${PYTHON_USEDEP}]
		dev-python/pybind11[${PYTHON_USEDEP}]
		dev-python/pygobject[${PYTHON_USEDEP}]
		dev-python/pyopengl[${PYTHON_USEDEP}]
		dev-python/python-xlib[${PYTHON_USEDEP}]
		dev-python/pyzmq[${PYTHON_USEDEP}]
		dev-python/yapps2[${PYTHON_USEDEP}]
	')
	!minimal? ( $(python_gen_cond_dep '
		dev-python/dbus-python[${PYTHON_USEDEP}]
		dev-python/pyside[uitools,${PYTHON_USEDEP}]
		dev-python/qscintilla[${PYTHON_USEDEP}]
		dev-python/qtpy[gui,opengl,svg,widgets,${PYTHON_USEDEP}]
		dev-qt/qtbase[X,opengl]
		dev-qt/qtdeclarative[opengl]
		dev-qt/qttools[opengl]
	') )
	qtpyvcp-deps? ( $(python_gen_cond_dep '
		dev-python/docopt[${PYTHON_USEDEP}]
		dev-python/psutil[${PYTHON_USEDEP}]
		dev-python/pyside[designer,gui,opengl,quick3d,svg,tools,uitools,widgets,${PYTHON_USEDEP}]
		dev-python/pyserial[${PYTHON_USEDEP}]
		dev-python/python-dateutil[${PYTHON_USEDEP}]
		dev-python/pyudev[${PYTHON_USEDEP}]
		dev-python/sqlalchemy[sqlite,${PYTHON_USEDEP}]
	') )
	dev-lang/tcl
	dev-lang/tk
	dev-libs/glib
	dev-libs/libedit
	dev-libs/libfmt
	dev-libs/libgpiod
	dev-libs/libmodbus
	dev-tcltk/blt
	dev-tcltk/bwidget
	dev-tcltk/tclx
	dev-util/intltool
	media-libs/mesa[X]
	net-libs/libtirpc
	sys-devel/gettext
	sys-libs/ncurses
	sys-process/procps
	sys-process/psmisc
	virtual/libudev
	virtual/libusb:1
	virtual/opengl
	x11-base/xorg-server[-minimal]
	x11-libs/gdk-pixbuf[gif]
	x11-libs/gtk+:3[X]
	x11-libs/gtksourceview:4
	x11-libs/libXinerama
"
DEPEND="
	${RDEPEND}
	app-text/asciidoc
	dev-ruby/asciidoctor
"

S_TOP="${S}"
S="${S}/src"

pkg_pretend() {
	CONFIG_CHECK+=" ~PREEMPT_RT"

	local CHECKREQS_DISK_BUILD=1G
	local CHECKREQS_DISK_USR=200M

	check_extra_config
	check-reqs_${EBUILD_PHASE_FUNC}
}

src_prepare() {
	default

	# Remove ldconfig from Makefile
	sed -i '/ldconfig/d' "${S}/Makefile"

	./autogen.sh || die
}

src_configure() {
	filter-lto

	default
}

src_install() {
	default

	python_optimize

	# Install menus and icons (don't know how to make CNC category in menu)
	doicon "${S_TOP}/debian/extras/usr/share/icons/hicolor/scalable/apps/linuxcnc-logo.svg"
	doicon "${S_TOP}/debian/extras/usr/share/icons/hicolor/scalable/apps/linuxcncicon.svg"
	domenu "${S_TOP}/share/applications/linuxcnc-latency.desktop"
	domenu "${S_TOP}/share/applications/linuxcnc-latency-histogram.desktop"
	domenu "${S_TOP}/share/applications/linuxcnc-pncconf.desktop"
	domenu "${S_TOP}/share/applications/linuxcnc-stepconf.desktop"
	domenu "${S_TOP}/share/applications/linuxcnc.desktop"

	# Do not compress documentation, .ini files need to be readily accessible
	docompress -x "/usr/share/doc/linuxcnc/examples"

	# Force install of nc_files directory to fix broken symlink
	cp -aL "${S_TOP}/nc_files" "${D}/usr/share/doc/linuxcnc/examples/"
}

pkg_postinst() {
	xdg_icon_cache_update
	xdg_desktop_database_update
	xdg_mimeinfo_database_update
}

pkg_postrm() {
	xdg_icon_cache_update
	xdg_desktop_database_update
	xdg_mimeinfo_database_update
}
