class Target < ISM::Software

    def prepareInstallation
        super

        moveFile(   path:       "#{buildPath}/usr",
                    newPath:    "#{stagedPath}/usr")
    end

end
