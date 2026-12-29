class Target < ISM::Software

    module Default
        LinuxPam = "Linux-Pam"
        LinuxPamEnabled = "--with-pam"
        LinuxPamDisabled = "--without-pam"
        Feature = "Xauth"
        Enabled = "--with-xauth=/usr/bin/xauth"
        Disabled = "--without-xauth"
    end

    def configure
        super

        linuxPamMode = Default::LinuxPamDisabled

        if option(name: Default::LinuxPam)
            linuxPamMode = Default::LinuxPamEnabled
        end

        platformOptions = Default::Disabled

        if option(name: Default::Feature)
            platformOptions = Default::Enabled
        end

        runLocalTool(name: "Configure",
                     arguments: "--prefix=/usr                                          \
                                 #{platformOptions}                                      \
                                 --sysconfdir=/etc/ssh                                   \
                                 --with-privsep-path=/var/lib/sshd                       \
                                 --with-default-path=/usr/bin                            \
                                 --with-superuser-path=/usr/sbin:/usr/bin                \
                                 #{linuxPamMode}                                         \
                                 --with-pid-dir=/run",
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

        createDirectory(path: "#{stagedPath}/etc/ssh")

        sshdConfigData = <<-CODE
        PermitRootLogin no
        CODE
        writeFile(path: "#{stagedPath}/etc/ssh/sshd_config",data: sshdConfigData)

        if option(name: "Linux-Pam")
            createDirectory(path: "#{stagedPath}/etc/pam.d")

            pamLoginData = <<-CODE
            auth      optional    pam_faildelay.so  delay=3000000
            auth      requisite   pam_nologin.so
            auth      include     system-auth
            account   required    pam_access.so
            account   include     system-account
            session   required    pam_env.so
            session   required    pam_limits.so
            session   required    pam_loginuid.so
            session   include     system-session
            password  include     system-password
            CODE
            writeFile(path: "#{stagedPath}/etc/pam.d/sshd",data: pamLoginData)

            sshdConfigData = <<-CODE
            UsePAM yes
            CODE
            addMissingFileContent(path: "#{stagedPath}etc/ssh/sshd_config",data: sshdConfigData)
        end

    end

end
