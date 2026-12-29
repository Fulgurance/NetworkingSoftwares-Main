class Target < ISM::Software

    def build
        super

        runMakeCommand(path: inSourceBuildPath)
    end

    def prepareInstallation
        super

        runMakeCommand( arguments:  "DESTDIR=#{stagedPath} PREFIX=/usr INSTALL_MAN=/usr/share/man install",
                    path:       inSourceBuildPath)
    end

end
