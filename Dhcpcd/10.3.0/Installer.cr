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

        if option(name: "Openrc")
            prepareOpenrcServiceInstallation(   path:   "#{workPath}/Dhcpcd-Init.d",
                                                name:   "dhcpcd")
        end
    end

    def deploy
        super


        if autoDeployServices
            if option(name: "Openrc")
                runRcUpdateCommand(arguments: "add dhcpcd default")
            end
        end
    end

end
