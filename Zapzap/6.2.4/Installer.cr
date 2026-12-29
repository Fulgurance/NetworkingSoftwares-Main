class Target < ISM::Software

    def build
        super

        runLocalTool(name: "Setup",
                     arguments: "build",
                     path: inSourceBuildPath)
    end
    
    def prepareInstallation
        super

        runLocalTool(name: "Setup",
                     arguments: "install --root #{stagedPath} --install-scripts /usr/bin --single-version-externally-managed",
                     path: inSourceBuildPath)

        createDirectory(path: "#{stagedPath}/usr")

        moveFile(   path:       "#{inSourceBuildPath}/share",
                    newPath:    "#{stagedPath}/usr/share")

    end

end
