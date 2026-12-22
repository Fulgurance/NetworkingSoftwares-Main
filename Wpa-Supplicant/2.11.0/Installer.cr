class Target < ISM::Software

    def prepare
        @buildDirectory = true
        @buildDirectoryNames["MainBuild"] = "wpa_supplicant"
        super
    end

    def configure
        super

        configData = <<-CODE
        CONFIG_BACKEND=file
        CONFIG_CTRL_IFACE=y
        CONFIG_DEBUG_FILE=y
        CONFIG_DEBUG_SYSLOG=y
        CONFIG_DEBUG_SYSLOG_FACILITY=LOG_DAEMON
        CONFIG_DRIVER_NL80211=y
        CONFIG_DRIVER_WEXT=y
        CONFIG_DRIVER_WIRED=y
        CONFIG_EAP_GTC=y
        CONFIG_EAP_LEAP=y
        CONFIG_EAP_MD5=y
        CONFIG_EAP_MSCHAPV2=y
        CONFIG_EAP_OTP=y
        CONFIG_EAP_PEAP=y
        CONFIG_EAP_TLS=y
        CONFIG_EAP_TTLS=y
        CONFIG_IEEE8021X_EAPOL=y
        CONFIG_IPV6=y
        CONFIG_LIBNL32=y
        CONFIG_PEERKEY=y
        CONFIG_PKCS12=y
        CONFIG_READLINE=y
        CONFIG_SMARTCARD=y
        CONFIG_WPS=y
        CFLAGS += -I/usr/include/libnl3
        CONFIG_CTRL_IFACE_DBUS=#{option(name: "Dbus") ? "y" : "n"}
        CONFIG_CTRL_IFACE_DBUS_NEW=#{option(name: "Dbus") ? "y" : "n"}
        CONFIG_CTRL_IFACE_DBUS_INTRO=#{option(name: "Dbus") ? "y" : "n"}
        CODE
        writeFile(path: "#{buildPath}/.config",data: configData)
    end

    def build
        super

        runMakeCommand( arguments:  "BINDIR=/usr/sbin LIBDIR=/usr/lib",
                    path:       buildPath)
    end

    def prepareInstallation
        super

        createDirectory(path: "#{stagedPath}usr/sbin")

        moveFile(   path: "#{buildPath}/wpa_cli",
                    newPath: "#{stagedPath}usr/sbin/wpa_cli")

        moveFile(   path: "#{buildPath}/wpa_passphrase",
                    newPath: "#{stagedPath}usr/sbin/wpa_passphrase")

        moveFile(   path: "#{buildPath}/wpa_supplicant",
                    newPath: "#{stagedPath}usr/sbin/wpa_supplicant")

        if option(name: "Dbus")
            createDirectory(path: "#{stagedPath}usr/share/dbus-1/system-services")
            createDirectory(path: "#{stagedPath}etc/dbus-1/system.d")

            moveFile(   path: "#{buildPath}/dbus/fi.w1.wpa_supplicant1.service",
                        newPath: "#{stagedPath}usr/share/dbus-1/system-services/fi.w1.wpa_supplicant1.service")

            moveFile(   path: "#{buildPath}/dbus/dbus-wpa_supplicant.conf",
                        newPath: "#{stagedPath}etc/dbus-1/system.d/wpa_supplicant.conf")
        end

        if option(name: "Openrc")
            prepareOpenrcServiceInstallation(   path:   "#{workPath}/Wpa-Supplicant-Init.d",
                                                name:   "wpa-supplicant")
        end
    end

    def install
        super

        if softwareIsInstalled(softwareName: "@Utilities-Main:Desktop-File-Utils")
            runUpdateDesktopDatabaseCommand(arguments: "-q")
        end
    end

    def deploy
        super



        if autoDeployServices
            if option(name: "Openrc")
                runRcUpdateCommand(arguments: "add wpa-supplicant default")
            end
        end
    end

end
