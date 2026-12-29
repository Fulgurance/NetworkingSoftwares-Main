class Target < ISM::Software

    def prepareInstallation
        super

        moveFile(   path:       "#{inSourceBuildPath}/usr",
                    newPath:    "#{stagedPath}/usr")
    end

end
