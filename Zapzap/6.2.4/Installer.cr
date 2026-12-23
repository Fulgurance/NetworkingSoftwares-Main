class Target < ISM::Software

    def build
        super

        runLocalTool(name: "Setup",
                     arguments: "build",
                     path: buildPath)
    end
    
    def prepareInstallation
        super

        runLocalTool(name: "Setup",
                     arguments: "install --root #{stagedPath} --install-scripts /usr/bin --single-version-externally-managed",
                     path: buildPath)

        createDirectory(path: "#{stagedPath}/usr")

        moveFile(   path:       "#{buildPath}/share",
                    newPath:    "#{stagedPath}/usr/share")

    end

end
