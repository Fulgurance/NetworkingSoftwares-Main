class Target < ISM::Software

    def configure
        super

        runMesonCommand(arguments:  "setup --wrap-mode=nofallback                                  \
                                    --reconfigure                           \
                                    #{buildPath}    \
                                    --prefix=/usr                           \
                                    --buildtype=release                     \
                                    -Dbash_completion=false                 \
                                    -Dqrtr=false                            \
                                    -Dmbim=false                            \
                                    -Dqmi=false                             \
                                    -Dsystemdsystemunitdir=no",
                        path:       sourcePath)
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
