class Target < ISM::Software

    def configure
        super

        runLocalTool(name: "Configure",
                     arguments: "--prefix=/usr                                          \
                                 --sysconfdir=/etc                                       \
                                 --localstatedir=/var                                    \
                                 --disable-static                                        \
                                 --disable-maintainer-mode                               \
                                 --with-systemd-journal=no                               \
                                 --with-systemd-suspend-resume                           \
                                 --enable-introspection=#{option(name: "Gobject-Introspection") ? "yes" : "no"}    \
                                 #{option(name: "Libmbim") ? "--with-mbim" : "--without-mbim"} \
                                 #{option(name: "Libqmi") ? "--with-qmi" : "--without-qmi"}",
                     path: inSourceBuildPath)
    end

    def build
        super

        runMakeCommand(path: inSourceBuildPath)
    end

    def prepareInstallation
        super

        runMakeCommand( arguments:  "DESTDIR=#{stagedPath} install",
                    path:       inSourceBuildPath)
    end

end
