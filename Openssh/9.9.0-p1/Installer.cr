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

        if option(Default::LinuxPam)
            linuxPamMode = Default::LinuxPamEnabled
        end

        platformOptions = Default::Disabled

        if option(Default::Feature)
            platformOptions = Default::Enabled
        end

        configureSource(arguments:  "--prefix=/usr                                          \
                                    #{platformOptions}                                      \
                                    --sysconfdir=/etc/ssh                                   \
                                    --with-privsep-path=/var/lib/sshd                       \
                                    --with-default-path=/usr/bin                            \
                                    --with-superuser-path=/usr/sbin:/usr/bin                \
                                    #{linuxPamMode}                                         \
                                    --with-pid-dir=/run",
                        path:       buildDirectoryPath)
    rescue ismFailure
        ISM::Error.propagate(ismFailure)
    end

    def build
        super

        makeSource(path: buildDirectoryPath)
    rescue ismFailure
        ISM::Error.propagate(ismFailure)
    end

    def prepareInstallation
        super

        makeSource( arguments:  "DESTDIR=#{builtSoftwareDirectoryPath}#{rootPath} install",
                    path:       buildDirectoryPath)

        makeDirectory("#{builtSoftwareDirectoryPath}#{rootPath}/etc/ssh")

        sshdConfigData = <<-CODE
        PermitRootLogin no
        CODE
        fileWriteData("#{builtSoftwareDirectoryPath}#{rootPath}/etc/ssh/sshd_config",sshdConfigData)

        if option("Linux-Pam")
            makeDirectory("#{builtSoftwareDirectoryPath}#{rootPath}/etc/pam.d")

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
            fileWriteData("#{builtSoftwareDirectoryPath}#{rootPath}/etc/pam.d/sshd",pamLoginData)

            if File.exists?("#{rootPath}etc/pam.d/sshd")
                copyFile(   "/etc/pam.d/sshd",
                            "#{builtSoftwareDirectoryPath}#{rootPath}etc/pam.d/sshd")
            else
                generateEmptyFile("#{builtSoftwareDirectoryPath}#{rootPath}etc/pam.d/sshd")
            end

            sshdData = <<-CODE
            session  required    pam_loginuid.so
            session  optional    pam_elogind.so
            CODE
            fileUpdateContent("#{builtSoftwareDirectoryPath}#{rootPath}etc/pam.d/sshd",sshdData)

            sshdConfigData = <<-CODE
            UsePAM yes
            CODE
            fileUpdateContent("#{builtSoftwareDirectoryPath}#{rootPath}etc/ssh/sshd_config",sshdConfigData)
        end

        if option("Openrc")
            prepareOpenrcServiceInstallation(   path:   "#{workDirectoryPath}/Sshd-Init.d",
                                                name:   "sshd")
        end
    rescue ismFailure
        ISM::Error.propagate(ismFailure)
    end

    def install
        super

        runSshKeygenCommand("-A")
    rescue ismFailure
        ISM::Error.propagate(ismFailure)
    end

    def deploy
        super


        if autoDeployServices
            if option("Openrc")
                runRcUpdateCommand("add sshd default")
            end
        end
    rescue ismFailure
        ISM::Error.propagate(ismFailure)
    end

end
