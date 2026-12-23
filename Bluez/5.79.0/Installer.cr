class Target < ISM::Software

    def prepare
        super

        runAutoreconfCommand(   arguments: "-fiv",
                                path: buildPath)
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
                     path: buildPath)
    end

    def build
        super

        runMakeCommand(path: buildPath)
    end

    def prepareInstallation
        super

        runMakeCommand( arguments:  "DESTDIR=#{stagedPath} install",
                    path:       buildPath)

        createDirectory(path: "#{stagedPath}/etc/bluetooth")
        createDirectory(path: "#{stagedPath}/usr/sbin")

        copyFile(   path: "#{buildPath}/src/main.conf",
                    targetPath: "#{stagedPath}/etc/bluetooth/main.conf")

        if option(name: "Openrc")
            prepareOpenrcServiceInstallation(   path:   "#{workPath}/Bluetooth-Init.d",
                                                name:   "bluetooth")
        end

        createSymlink(   target: "../libexec/bluetooth/bluetoothd",
                    path:   "#{stagedPath}/usr/sbin/bluetoothd",
                    type:   :symbolicLinkByOverwrite)
    end

    def deploy
        super


        if autoDeployServices
            if option(name: "Openrc")
                runRcUpdateCommand(arguments: "add bluetooth default")
            end
        end
    end

end
