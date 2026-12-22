class Target < ISM::Software

    def prepare
        @buildDirectory = true
        super
    end
    
    def configure
        super

        runCmakeCommand(arguments:  "-DCMAKE_INSTALL_PREFIX=/usr                            \
                                    -DCMAKE_BUILD_TYPE=Release                              \
                                    -DCMAKE_INSTALL_DOCDIR=/usr/share/doc/#{versionName}    \
                                    -Wno-dev                                                \
                                    -G Ninja                                                \
                                    ..",
                        path:       buildPath)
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
    end

end
