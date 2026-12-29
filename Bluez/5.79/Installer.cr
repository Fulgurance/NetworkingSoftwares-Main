class Target < ISM::Software

    def prepare
        super

        runAutoreconfCommand(   arguments: "-fiv",
                                path: sourcePath)
    end

    def configure
        super

        runLocalTool(name: "Configure",
                     arguments: "--prefix=/usr          \
                                 --sysconfdir=/etc       \
                                 --localstatedir=/var    \
                                 --enable-library        \
                                 --disable-manpages      \
                                 --disable-systemd",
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

        createDirectory(path: "#{stagedPath}/etc/bluetooth")
        createDirectory(path: "#{stagedPath}/usr/sbin")

        copyFile(   path: "#{inSourceBuildPath}/src/main.conf",
                    targetPath: "#{stagedPath}/etc/bluetooth/main.conf")

        createSymlink(   target: "../libexec/bluetooth/bluetoothd",
                    path:   "#{stagedPath}/usr/sbin/bluetoothd",
                    type:   :symbolicLinkByOverwrite)
    end

end
