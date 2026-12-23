class Target < ISM::Software

    def prepare
        @buildDirectory = true
        super
    end

    def configure
        super

        runMesonCommand(arguments:  "setup --wrap-mode=nofallback                                                                  \
                                    --reconfigure                                                           \
                                    #{@buildDirectoryNames["MainBuild"]}                                    \
                                    --prefix=/usr                                                           \
                                    --buildtype=release                                                     \
                                    -Dtests=no                                                              \
                                    -Dintrospection=#{option(name: "Gobject-Introspection") ? "true" : "false"}   \
                                    -Dlibaudit=no                                                           \
                                    -Dlibpsl=#{option(name: "Libpsl") ? "true" : "false"}                         \
                                    -Dnmtui=#{option(name: "Newt") ? "true" : "false"}                            \
                                    -Dovs=false                                                             \
                                    -Dppp=#{option(name: "Ppp") ? "true" : "false"}                               \
                                    -Dselinux=false                                                         \
                                    -Dsession_tracking=elogind                                              \
                                    -Dmodem_manager=#{option(name: "ModemManager") ? "true" : "false"}            \
                                    -Dsystemdsystemunitdir=no                                               \
                                    -Dsystemd_journal=false                                                 \
                                    -Dqt=false                                                              \
                                    -Ddnsmasq=/usr/sbin/dnsmasq                                             \
                                    -Dpolkit=#{option(name: "Polkit") ? "true" : "false"}",
                        path:       sourcePath,
                        environment:    {"CXXFLAGS" => "#{extraCxxFlags} -O2 -fPIC"})
    end

    def build
        super

        runNinjaCommand(path: buildPath)
    end

    def prepareInstallation
        super

        runNinjaCommand(arguments:      "install",
                        path:           buildPath,
                        environment:    {"DESTDIR" => "#{stagedPath}"})

        createDirectory(path: "#{stagedPath}etc/NetworkManager/dispatcher.d/")

        moveFile(   path: "#{sourcePath}/10-openrc-status",
                    newPath: "#{stagedPath}etc/NetworkManager/dispatcher.d/10-openrc-status")

        if option(name: "Openrc")
            prepareOpenrcServiceInstallation(   path:   "#{workPath}/NetworkManager-Init.d",
                                                name:   "networkmanager")
        end
    end

    def deploy
        super


        if autoDeployServices
            if option(name: "Openrc")
                runRcUpdateCommand(arguments: "add networkmanager default")
            end
        end
    end

end
