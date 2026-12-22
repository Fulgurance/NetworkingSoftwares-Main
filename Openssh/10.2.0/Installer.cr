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

        runConfigureCommand(arguments:  "--prefix=/usr                                          \
                                    #{platformOptions}                                      \
                                    --sysconfdir=/etc/ssh                                   \
                                    --with-privsep-path=/var/lib/sshd                       \
                                    --with-default-path=/usr/bin                            \
                                    --with-superuser-path=/usr/sbin:/usr/bin                \
                                    #{linuxPamMode}                                         \
                                    --with-pid-dir=/run",
                        path:       buildPath)
    rescue ismFailure
        ISM::Error.propagate(ismFailure)
    end

    def build
        super

        runMakeCommand(path: buildPath)
    rescue ismFailure
        ISM::Error.propagate(ismFailure)
    end

    def prepareInstallation
        super

        runMakeCommand( arguments:  "DESTDIR=#{stagedPath} install",
                    path:       buildPath)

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
            session   include     system-session
            password  include     system-password
            CODE
            writeFile(path: "#{stagedPath}/etc/pam.d/sshd",data: pamLoginData)

            if pathExists?(path: "/etc/pam.d/sshd", type: :target)
                copyFile(   path: "/etc/pam.d/sshd",
                            targetPath: "#{stagedPath}etc/pam.d/sshd")
            else
                createFile(path: "#{stagedPath}etc/pam.d/sshd")
            end

            sshdData = <<-CODE
            session  required    pam_loginuid.so
            session  optional    pam_elogind.so
            CODE
            addMissingFileContent(path: "#{stagedPath}etc/pam.d/sshd",data: sshdData)

            sshdConfigData = <<-CODE
            UsePAM yes
            CODE
            addMissingFileContent(path: "#{stagedPath}etc/ssh/sshd_config",data: sshdConfigData)
        end

        if option(name: "Openrc")
            prepareOpenrcServiceInstallation(   path:   "#{workPath}/Sshd-Init.d",
                                                name:   "sshd")
        end
    rescue ismFailure
        ISM::Error.propagate(ismFailure)
    end

    def install
        super

        runSshKeygenCommand(arguments: "-A")
    rescue ismFailure
        ISM::Error.propagate(ismFailure)
    end

    def deploy
        super


        if autoDeployServices
            if option(name: "Openrc")
                runRcUpdateCommand(arguments: "add sshd default")
            end
        end
    rescue ismFailure
        ISM::Error.propagate(ismFailure)
    end

end
