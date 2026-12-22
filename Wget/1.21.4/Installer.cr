class Target < ISM::Software
    
    def configure
        super
        runConfigureCommand(arguments:  "--prefix=/usr      \
                                    --sysconfdir=/etc   \
                                    --with-ssl=openssl",
                        path:       buildPath)
    end

    def build
        super
        runMakeCommand(path: buildPath)
    end
    
    def prepareInstallation
        super
        runMakeCommand( arguments:  "DESTDIR=#{stagedPath} install",
                    path:       buildPath)
    end

end
