class Target < ISM::Software

    def build
        super

        runMakeCommand( arguments: "PREFIX=/usr",
                    path: buildPath)
    end

    def prepareInstallation
        super

        runMakeCommand( arguments:  "PREFIX=/usr DESTDIR=#{stagedPath} install",
                    path:       buildPath)

        createDirectory(path: "#{stagedPath}etc/conf.d")

        dnsmasqData = <<-CODE
        DNSMASQ_OPTS="--user=dnsmasq --group=dnsmasq"
        CODE
        writeFile(path: "#{stagedPath}etc/conf.d/dnsmasq",data: dnsmasqData)

        if option(name: "Openrc")
            prepareOpenrcServiceInstallation(   path:   "#{workPath}/Dnsmasq-Init.d",
                                                name:   "dnsmasq")
        end
    end

    def showInformations
        super

        showInfo(message: "After the installation, if you wish a user able to use Dnsmasq, add it in the dnsmasq system group")
    end

    def deploy
        if autoDeployServices
            if option(name: "Openrc")
                runRcUpdateCommand(arguments: "add dnsmasq default")
            end
        end
    end

end
