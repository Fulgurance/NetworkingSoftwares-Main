class Target < ISM::Software

    def prepareInstallation
        super

        moveFile(   path:       "#{inSourceBuildPath}/etc",
                    newPath:    "#{stagedPath}/etc")

        moveFile(   path:       "#{inSourceBuildPath}/usr",
                    newPath:    "#{stagedPath}/usr")

        moveFile(   path:       "#{inSourceBuildPath}/var",
                    newPath:    "#{stagedPath}/var")

    end

end
