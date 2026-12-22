class Target < ISM::Software

    def prepare
        @buildDirectory = true
        @buildDirectoryNames["MainBuild"] = "src"

        super
    end

    def configure
        super

        runConfigureCommand(arguments:  "--prefix=/usr              \
                                    --sysconfdir=/etc           \
                                    --localstatedir=/var/lib    \
                                    --runstatedir=/run          \
                                    --with-system-et            \
                                    --with-system-ss            \
                                    --with-system-verto=no      \
                                    --enable-dns-for-realm",
                        path:       buildPath,
                        configureDirectory: @buildDirectoryNames["MainBuild"])
    end

    def build
        super

        runMakeCommand(path: buildPath)
    end

    def prepareInstallation
        super

        runMakeCommand( arguments:  "DESTDIR=#{stagedPath} install",
                    path:       buildPath)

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

        if option(name: "Openrc")
            prepareOpenrcServiceInstallation(   path:  "#{workPath}/Mit-Krb5kadmind-Init.d",
                                                name:   "mit-krb5kadmind")

            prepareOpenrcServiceInstallation(   path:  "#{workPath}/Mit-Krb5kdc-Init.d",
                                                name:   "mit-krb5kdc")

            prepareOpenrcServiceInstallation(   path:  "#{workPath}/Mit-Krb5kpropd-Init.d",
                                                name:   "mit-krb5kpropd")
        end
    end

end
