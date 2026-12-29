class Target < ISM::Software
    
    def build
        super

        runMakeCommand( arguments:  "NETNS_RUN_DIR=/run/netns",
                    path:       inSourceBuildPath)
    end
    
    def prepareInstallation
        super

        runMakeCommand( arguments:  "SBINDIR=/usr/sbin DESTDIR=#{stagedPath} install",
                    path:       inSourceBuildPath)
    end

end
