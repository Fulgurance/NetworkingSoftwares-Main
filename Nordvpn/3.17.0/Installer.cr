class Target < ISM::Software

    def prepareInstallation
        super

        moveFile(   path:       "#{buildPath}/etc",
                    newPath:    "#{stagedPath}/etc")

        moveFile(   path:       "#{buildPath}/usr",
                    newPath:    "#{stagedPath}/usr")

        moveFile(   path:       "#{buildPath}/var",
                    newPath:    "#{stagedPath}/var")

    end

end
