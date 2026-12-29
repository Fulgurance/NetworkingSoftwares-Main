class Target < ISM::Software

    def configure
        super

        runLocalTool(name: "Configure",
                     arguments: "--prefix=/usr              \
                                 --sysconfdir=/etc           \
                                 --localstatedir=/var/lib    \
                                 --runstatedir=/run          \
                                 --with-system-et            \
                                 --with-system-ss            \
                                 --with-system-verto=no      \
                                 --enable-dns-for-realm",
                     path: "#{inSourceBuildPath}/src")
    end

    def build
        super

        runMakeCommand(path: "#{inSourceBuildPath}/src")
    end

    def prepareInstallation
        super

        runMakeCommand( arguments:  "DESTDIR=#{stagedPath} install",
                    path:       "#{inSourceBuildPath}/src")

        createDirectory(path: "#{stagedPath}etc/conf.d")

        mitKrb5kadmindData = <<-CODE
        KADMIND_OPTS=""
        CODE
        writeFile(path: "#{stagedPath}etc/conf.d/mit-krb5kadmind",data: mitKrb5kadmindData)

        mitKrb5kdcData = <<-CODE
        KDC_OPTS=""
        CODE
        writeFile(path: "#{stagedPath}etc/conf.d/mit-krb5kdc",data: mitKrb5kdcData)

        mitKrb5kpropdData = <<-CODE
        KPROPD_OPTS=""
        CODE
        writeFile(path: "#{stagedPath}etc/conf.d/mit-krb5kpropd",data: mitKrb5kpropdData)

    end

end
