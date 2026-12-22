class Target < ISM::Software

    def configure
        super

        runConfigureCommand(arguments:  "--prefix=/usr                                          \
                                    --sysconfdir=/etc                                       \
                                    --localstatedir=/var                                    \
                                    --disable-static                                        \
                                    --disable-maintainer-mode                               \
                                    --with-systemd-journal=no                               \
                                    --with-systemd-suspend-resume                           \
                                    --enable-introspection=#{option(name: "Gobject-Introspection") ? "yes" : "no"}    \
                                    #{option(name: "Libmbim") ? "--with-mbim" : "--without-mbim"} \
                                    #{option(name: "Libqmi") ? "--with-qmi" : "--without-qmi"}",
                        path:       buildPath)
    end

    def build
        super

        runMakeCommand(path: buildPath)
    end

    def prepareInstallation
        super

        runMakeCommand( arguments:  "DESTDIR=#{stagedPath} install",
                    path:       buildPath)
    end

end
