class Target < ISM::Software

    def configure
        super
        runLocalTool(name: "Configure",
                     arguments: "--prefix=/usr          \
                                 --bindir=/usr/bin       \
                                 --localstatedir=/var    \
                                 --disable-logger        \
                                 --disable-whois         \
                                 --disable-rcp           \
                                 --disable-rexec         \
                                 --disable-rlogin        \
                                 --disable-rsh           \
                                 --disable-server",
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

        createDirectory(path: "#{stagedPath}/usr/sbin")

        moveFile(   path: "#{stagedPath}/usr/bin/ifconfig",
                    newPath: "#{stagedPath}/usr/sbin/ifconfig")
    end

end
