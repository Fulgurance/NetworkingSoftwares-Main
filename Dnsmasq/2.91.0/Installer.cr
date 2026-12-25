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

    end

end
