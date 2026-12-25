class Target < ISM::Software

    def configure
        super

        runLocalTool(name: "Configure",
                     arguments: "--prefix=/usr                  \
                                 --sysconfdir=/etc               \
                                 --libexecdir=/usr/lib/dhcpcd    \
                                 --dbdir=/var/lib/dhcpcd         \
                                 --runstatedir=/run              \
                                 --privsepuser=dhcpcd",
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

        createDirectory(path: "#{stagedPath}var/lib/dhcpcd")

    end

end
