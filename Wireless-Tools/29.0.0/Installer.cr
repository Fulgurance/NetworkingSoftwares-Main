class Target < ISM::Software

    def build
        super

        runMakeCommand(path: buildPath)
    end

    def prepareInstallation
        super

        runMakeCommand( arguments:  "DESTDIR=#{stagedPath} PREFIX=/usr INSTALL_MAN=/usr/share/man install",
                    path:       buildPath)
    end

end
